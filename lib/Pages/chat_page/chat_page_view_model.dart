import 'dart:async';
import 'dart:io';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';

import 'package:reins/Constants/constants.dart';
import 'package:reins/Models/ai_model.dart';
import 'package:reins/Models/api_exception.dart';
import 'package:reins/Models/chat.dart';
import 'package:reins/Models/chat_message.dart';
import 'package:reins/Models/chat_preset.dart';
import 'package:reins/Providers/chat_provider.dart';
import 'package:reins/Services/services.dart';
import 'package:reins/l10n/app_localizations.dart';
import 'package:reins/l10n/app_localizations_en.dart';

class ChatPageViewModel extends ChangeNotifier {
  final ChatProvider _chatProvider;
  final PermissionService _permissionService;
  final ImageService _imageService;

  ChatPageViewModel({
    required ChatProvider chatProvider,
    required PermissionService permissionService,
    required ImageService imageService,
  }) : _chatProvider = chatProvider,
       _permissionService = permissionService,
       _imageService = imageService {
    _initialize();
  }

  // ============================================================
  // Page State
  // ============================================================

  /// The selected model for new chats
  AiModel? _selectedModel;
  AiModel? get selectedModel => _selectedModel;

  /// The model used by the active chat, or the remembered choice for a new one.
  AiModel? get currentModel {
    final chatModelId = currentChat?.model;
    if (chatModelId == null) return _selectedModel;
    if (_selectedModel?.id == chatModelId) return _selectedModel;
    return _chatProvider.findAvailableModel(chatModelId) ??
        AiModel(id: chatModelId);
  }

  /// The active localizations, used to build the preset list.
  AppLocalizations? _localizations;

  /// The list of chat presets
  List<ChatPreset> _presets = ChatPresets.randomPresets(AppLocalizationsEn());
  List<ChatPreset> get presets => _presets;

  /// The text field controller
  final TextEditingController textFieldController = TextEditingController();

  /// Whether the text field has text
  bool get hasText => textFieldController.text.trim().isNotEmpty;

  /// The app lifecycle listener for cleanup
  late final AppLifecycleListener _appLifecycleListener;

  /// The Hive settings subscription
  late final StreamSubscription _settingsSubscription;

  bool get isApiConfigured => _chatProvider.hasApiConfig;

  // ============================================================
  // Initialization
  // ============================================================

  void _initialize() {
    // Listen to ChatProvider changes and forward notifications
    _chatProvider.addListener(_onChatProviderChanged);

    // Listen to text field changes to update UI (e.g., send button visibility)
    textFieldController.addListener(_onTextFieldChanged);

    // Restore the model the user selected last.
    final lastModel = _chatProvider.lastSelectedModel;
    if (lastModel != null && lastModel.isNotEmpty) {
      _selectedModel = AiModel(id: lastModel);
    }

    // If the API configuration changes, the cached model list is stale and
    // the selected model may not exist anymore.
    _settingsSubscription = Hive.box('settings')
        .watch(key: SettingsKeys.apiBaseUrl)
        .listen((event) {
          _selectedModel = null;
          notifyListeners();
        });

    // Listen for app exit to delete unused attached images
    _appLifecycleListener = AppLifecycleListener(
      onExitRequested: () async {
        await _imageService.deleteImages(imageFiles);
        return AppExitResponse.exit;
      },
    );
  }

  /// Supplies the active localizations so the preset list follows the app language.
  ///
  /// Called by the view when its dependencies change (locale switch).
  void updateLocalizations(AppLocalizations localizations) {
    if (identical(_localizations, localizations)) return;

    _localizations = localizations;
    _presets = ChatPresets.randomPresets(localizations);
    _chatProvider.updateLocalizations(localizations);

    // The view hands the localizations over from `didChangeDependencies`,
    // which runs while the widget tree is being built. Notifying the
    // listeners there would mark the tree as dirty during the build phase,
    // so the notification is deferred to the end of the frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed) return;
      notifyListeners();
    });
  }

  void _onChatProviderChanged() {
    notifyListeners();
  }

  void _onTextFieldChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;

    _chatProvider.removeListener(_onChatProviderChanged);
    textFieldController.removeListener(_onTextFieldChanged);
    textFieldController.dispose();
    _appLifecycleListener.dispose();
    unawaited(_settingsSubscription.cancel());
    super.dispose();
  }

  /// Whether the view model was disposed; a deferred notification must not
  /// touch a disposed notifier.
  bool _disposed = false;

  // ============================================================
  // ChatProvider State (Proxied)
  // ============================================================

  /// The list of messages in the current chat
  List<ChatMessage> get messages => _chatProvider.messages;

  /// The current chat
  Chat? get currentChat => _chatProvider.currentChat;

  /// Whether the current chat is streaming a response
  bool get isStreaming => _chatProvider.isCurrentChatStreaming;

  /// Whether the current chat is thinking (waiting for response)
  bool get isThinking => _chatProvider.isCurrentChatThinking;

  /// The current chat error, if any
  ApiException? get currentError => _chatProvider.currentChatError;

  /// Emits whenever a new answer starts streaming.
  Stream<void> get generationStarts => _chatProvider.generationStarts;

  /// The signal that the content of the streaming answer changed.
  ///
  /// The bubble of the streaming message listens to it, so a token rebuilds
  /// that bubble and nothing else.
  Listenable get streamingContent => _chatProvider.streamingContent;

  /// The id of the message that is streaming right now.
  String? get streamingMessageId => _chatProvider.streamingMessageId;

  /// Whether the chat holds messages that are not on the screen yet.
  bool get hasOlderMessages => _chatProvider.hasOlderMessages;

  /// Whether the older messages are being loaded right now.
  bool get isLoadingOlderMessages => _chatProvider.isLoadingOlderMessages;

  /// Loads the messages that come before the ones on the screen.
  Future<void> loadOlderMessages() => _chatProvider.loadOlderMessages();

  // ============================================================
  // ChatProvider Actions (Delegated)
  // ============================================================

  /// Cancels the current streaming response
  void cancelStreaming() {
    _chatProvider.cancelCurrentStreaming();
  }

  /// Retries the last prompt
  Future<void> retryLastPrompt() async {
    await _chatProvider.retryLastPrompt();
  }

  // ============================================================
  // Model Selection
  // ============================================================

  /// Sets the selected model
  void setSelectedModel(AiModel? model) {
    _selectedModel = model;
    _chatProvider.rememberSelectedModel(model?.id);
    notifyListeners();
  }

  /// Applies a model picked from the input field.
  ///
  /// An existing chat keeps its own model; without one, the choice is
  /// remembered for the next chat. This preserves both former entry points.
  Future<void> selectModel(AiModel model) async {
    if (_chatProvider.currentChat != null) {
      await _chatProvider.updateCurrentChat(newModel: model.id);
      return;
    }

    setSelectedModel(model);
  }

  // ============================================================
  // Text Field
  // ============================================================

  /// Sets the text field value (e.g., for presets)
  void setTextFieldValue(String value) {
    textFieldController.text = value;
  }

  /// Gets and clears the text field value (for sending)
  String _takeTextFieldValue() {
    final value = textFieldController.text;
    textFieldController.clear();
    return value;
  }

  // ============================================================
  // Image Attachments
  // ============================================================

  final List<File> _imageFiles = [];

  /// The list of attached image files
  List<File> get imageFiles => List.unmodifiable(_imageFiles);

  /// Whether there are any image attachments
  bool get hasImageAttachments => _imageFiles.isNotEmpty;

  /// Handles image picking and compression
  Future<void> pickImages({
    VoidCallback? onPermissionDenied,
    int quality = 10,
  }) async {
    // Check permissions
    final hasPermission = await _permissionService.requestPhotoPermission(
      onDenied: onPermissionDenied,
    );
    if (!hasPermission) return;

    // Pick images
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);

    if (pickedImage == null) return;

    // Compress and save
    final compressedFile = await _imageService.compressAndSave(
      pickedImage.path,
      quality: quality,
    );

    // Add an empty path if the image could not be compressed to show error
    if (compressedFile != null) {
      _imageFiles.add(compressedFile);
    } else {
      _imageFiles.add(File(''));
    }

    notifyListeners();
  }

  /// Deletes a single image and removes it from the list
  Future<void> removeImage(File imageFile) async {
    await _imageService.deleteImage(imageFile);
    _imageFiles.remove(imageFile);
    notifyListeners();
  }

  /// Gets and clears the current images (for sending).
  ///
  /// Attachments that cannot be read are dropped: they exist only to show the
  /// error placeholder in the attachment row and must neither be stored in the
  /// database nor be sent to the endpoint.
  Future<List<File>> _takeImages() async {
    final images = _imageFiles.toList();
    _imageFiles.clear();

    final usable = <File>[];
    for (final image in images) {
      if (await image.exists()) {
        usable.add(image);
      }
    }

    return usable;
  }

  // ============================================================
  // Operations
  // ============================================================

  /// Handles sending a message
  /// Returns true if the message was sent successfully
  Future<bool> sendMessage({
    required Future<void> Function() onModelSelectionRequired,
    required void Function() onApiNotConfigured,
  }) async {
    // Early return if nothing to send or currently streaming
    if (!hasText || isStreaming) {
      return false;
    }

    // Check if the API is configured
    if (!isApiConfigured) {
      onApiNotConfigured();
      return false;
    }

    // If no current chat, need to create one
    if (_chatProvider.currentChat == null) {
      // If no model selected, request selection
      if (_selectedModel == null) {
        await onModelSelectionRequired();
      }

      // If still no model after selection, abort
      if (_selectedModel == null) {
        return false;
      }

      // Create a new chat with the selected model
      await _chatProvider.createNewChat(_selectedModel!);

      // The title belongs to this chat, even if the user switches chats
      // while the answer is streaming.
      final chat = _chatProvider.currentChat;

      // Take the prompt and images and refresh the presets
      final prompt = _takeTextFieldValue();
      final images = await _takeImages();
      _presets = ChatPresets.randomPresets(
        _localizations ?? AppLocalizationsEn(),
      );

      // Notify listeners
      notifyListeners();

      // Send the prompt
      await _chatProvider.sendPrompt(prompt, images: images);

      // Generate title for the new chat
      if (chat != null) {
        await _chatProvider.generateTitleForChat(chat, prompt.trim());
      }
    } else {
      // Get and clear the prompt and images
      final prompt = _takeTextFieldValue();
      final images = await _takeImages();

      // Notify listeners (text field is cleared)
      notifyListeners();

      // Send the prompt
      await _chatProvider.sendPrompt(prompt, images: images);
    }

    return true;
  }
}
