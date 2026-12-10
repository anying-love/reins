// The provider fake mirrors fire-and-forget Hive writes.
// ignore_for_file: discarded_futures

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'package:reins/Constants/constants.dart';
import 'package:reins/Models/chat.dart';
import 'package:reins/Models/api_exception.dart';
import 'package:reins/Models/chat_message.dart';
import 'package:reins/Models/ai_model.dart';
import 'package:reins/Pages/chat_page/chat_page_view_model.dart';
import 'package:reins/Providers/chat_provider.dart';
import 'package:reins/Services/services.dart';
import 'package:reins/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeChatProvider fakeChatProvider;
  late FakePermissionService fakePermissionService;
  late FakeImageService fakeImageService;
  late ChatPageViewModel viewModel;

  setUpAll(() async {
    // Setup fake path provider for Hive
    PathProviderPlatform.instance = FakePathProviderPlatform();

    // Initialize Hive for testing
    final testDir = path.join(Directory.current.path, 'test', 'assets');

    // A leftover box from a previous run would restore the selected model.
    final settingsFile = File(path.join(testDir, 'settings.hive'));
    if (settingsFile.existsSync()) {
      settingsFile.deleteSync();
    }

    Hive.init(testDir);
    await Hive.openBox('settings');
  });

  setUp(() async {
    fakeChatProvider = FakeChatProvider();
    fakePermissionService = FakePermissionService();
    fakeImageService = FakeImageService();

    // Ensure the API is configured for most tests
    await Hive.box(
      'settings',
    ).put(SettingsKeys.apiBaseUrl, 'https://api.example.com/v1');

    viewModel = ChatPageViewModel(
      chatProvider: fakeChatProvider,
      permissionService: fakePermissionService,
      imageService: fakeImageService,
    );
  });

  tearDown(() {
    viewModel.dispose();
  });

  tearDownAll(() async {
    await Hive.close();
  });

  group('Initial State', () {
    test('selectedModel should be null initially', () {
      expect(viewModel.selectedModel, isNull);
    });

    test('presets should not be empty', () {
      expect(viewModel.presets, isNotEmpty);
    });

    test('hasText should be false initially', () {
      expect(viewModel.hasText, isFalse);
    });

    test('imageFiles should be empty initially', () {
      expect(viewModel.imageFiles, isEmpty);
    });

    test('hasImageAttachments should be false initially', () {
      expect(viewModel.hasImageAttachments, isFalse);
    });
  });

  group('Model Selection', () {
    test('setSelectedModel should update selectedModel', () {
      final model = createTestModel('gpt-4o-mini');

      viewModel.setSelectedModel(model);

      expect(viewModel.selectedModel, model);
    });

    test('setSelectedModel should notify listeners', () {
      final model = createTestModel('gpt-4o-mini');
      var notified = false;
      viewModel.addListener(() => notified = true);

      viewModel.setSelectedModel(model);

      expect(notified, isTrue);
    });

    test('setSelectedModel with null should clear selection', () {
      final model = createTestModel('gpt-4o-mini');
      viewModel.setSelectedModel(model);

      viewModel.setSelectedModel(null);

      expect(viewModel.selectedModel, isNull);
    });
  });

  group('Text Field', () {
    test('setTextFieldValue should update text field', () {
      viewModel.setTextFieldValue('Hello');

      expect(viewModel.textFieldController.text, 'Hello');
    });

    test('hasText should return true when text field has content', () {
      viewModel.setTextFieldValue('Hello');

      expect(viewModel.hasText, isTrue);
    });

    test('hasText should return false for whitespace only', () {
      viewModel.setTextFieldValue('   ');

      expect(viewModel.hasText, isFalse);
    });

    test('textFieldController changes should notify listeners', () {
      var notifyCount = 0;
      viewModel.addListener(() => notifyCount++);

      viewModel.textFieldController.text = 'Test';

      expect(notifyCount, 1);
    });
  });

  group('ChatProvider State (Proxied)', () {
    test('messages should proxy ChatProvider messages', () {
      final messages = [ChatMessage('Hello', role: ChatMessageRole.user)];
      fakeChatProvider.setMessages(messages);

      expect(viewModel.messages, messages);
    });

    test('currentChat should proxy ChatProvider currentChat', () {
      final chat = createTestChat('test-id');
      fakeChatProvider.setCurrentChat(chat);

      expect(viewModel.currentChat, chat);
    });

    test('isStreaming should proxy ChatProvider isCurrentChatStreaming', () {
      fakeChatProvider.setIsStreaming(true);

      expect(viewModel.isStreaming, isTrue);
    });

    test('isThinking should proxy ChatProvider isCurrentChatThinking', () {
      fakeChatProvider.setIsThinking(true);

      expect(viewModel.isThinking, isTrue);
    });

    test('currentError should proxy ChatProvider currentChatError', () {
      final error = ApiException(errorKey: ApiErrorKey.generic);
      fakeChatProvider.setCurrentError(error);

      expect(viewModel.currentError, error);
    });

    test('ChatProvider changes should notify ViewModel listeners', () {
      var notified = false;
      viewModel.addListener(() => notified = true);

      fakeChatProvider.triggerNotifyListeners();

      expect(notified, isTrue);
    });
  });

  group('ChatProvider Actions (Delegated)', () {
    test('cancelStreaming should delegate to ChatProvider', () {
      viewModel.cancelStreaming();

      expect(fakeChatProvider.cancelStreamingCalled, isTrue);
    });

    test('retryLastPrompt should delegate to ChatProvider', () async {
      await viewModel.retryLastPrompt();

      expect(fakeChatProvider.retryLastPromptCalled, isTrue);
    });
  });

  group('sendMessage', () {
    test('should return false when text field is empty', () async {
      final result = await viewModel.sendMessage(
        onModelSelectionRequired: () async {},
        onApiNotConfigured: () {},
      );

      expect(result, isFalse);
    });

    test('should return false when currently streaming', () async {
      viewModel.setTextFieldValue('Hello');
      fakeChatProvider.setIsStreaming(true);

      final result = await viewModel.sendMessage(
        onModelSelectionRequired: () async {},
        onApiNotConfigured: () {},
      );

      expect(result, isFalse);
    });

    test('should call onApiNotConfigured when server not configured', () async {
      await Hive.box('settings').delete(SettingsKeys.apiBaseUrl);
      viewModel.setTextFieldValue('Hello');
      var serverNotConfiguredCalled = false;

      final result = await viewModel.sendMessage(
        onModelSelectionRequired: () async {},
        onApiNotConfigured: () => serverNotConfiguredCalled = true,
      );

      expect(result, isFalse);
      expect(serverNotConfiguredCalled, isTrue);
    });

    test(
      'should call onModelSelectionRequired when no model selected and no current chat',
      () async {
        viewModel.setTextFieldValue('Hello');
        var modelSelectionCalled = false;

        await viewModel.sendMessage(
          onModelSelectionRequired: () async {
            modelSelectionCalled = true;
          },
          onApiNotConfigured: () {},
        );

        expect(modelSelectionCalled, isTrue);
      },
    );

    test(
      'should return false if no model selected after selection callback',
      () async {
        viewModel.setTextFieldValue('Hello');

        final result = await viewModel.sendMessage(
          onModelSelectionRequired: () async {},
          onApiNotConfigured: () {},
        );

        expect(result, isFalse);
      },
    );

    test(
      'should create new chat and send message when model selected',
      () async {
        viewModel.setTextFieldValue('Hello');
        final model = createTestModel('gpt-4o-mini');
        viewModel.setSelectedModel(model);

        final result = await viewModel.sendMessage(
          onModelSelectionRequired: () async {},
          onApiNotConfigured: () {},
        );

        expect(result, isTrue);
        expect(fakeChatProvider.createNewChatCalled, isTrue);
        expect(fakeChatProvider.sendPromptCalled, isTrue);
        expect(fakeChatProvider.generateTitleCalled, isTrue);
      },
    );

    test('should clear text field after sending', () async {
      viewModel.setTextFieldValue('Hello');
      viewModel.setSelectedModel(createTestModel('gpt-4o-mini'));

      await viewModel.sendMessage(
        onModelSelectionRequired: () async {},
        onApiNotConfigured: () {},
      );

      expect(viewModel.textFieldController.text, isEmpty);
    });

    test('should send message directly when current chat exists', () async {
      viewModel.setTextFieldValue('Hello');
      fakeChatProvider.setCurrentChat(createTestChat('test-id'));

      final result = await viewModel.sendMessage(
        onModelSelectionRequired: () async {},
        onApiNotConfigured: () {},
      );

      expect(result, isTrue);
      expect(fakeChatProvider.createNewChatCalled, isFalse);
      expect(fakeChatProvider.sendPromptCalled, isTrue);
      expect(fakeChatProvider.generateTitleCalled, isFalse);
    });
  });

  group('isApiConfigured', () {
    test('should return true when the API address is set', () {
      expect(viewModel.isApiConfigured, isTrue);
    });

    test('should return false when the API address is null', () async {
      await Hive.box('settings').delete(SettingsKeys.apiBaseUrl);

      expect(viewModel.isApiConfigured, isFalse);
    });
  });
}

// ============================================================
// Test Helpers
// ============================================================

AiModel createTestModel(String id) {
  return AiModel(id: id);
}

Chat createTestChat(String id) {
  return Chat(
    id: id,
    model: 'gpt-4o-mini',
    title: 'Test Chat',
    options: ChatOptions(),
    systemPrompt: null,
  );
}

// ============================================================
// Fake Classes
// ============================================================

class FakeChatProvider extends ChangeNotifier implements ChatProvider {
  List<ChatMessage> _messages = [];
  Chat? _currentChat;
  bool _isStreaming = false;
  bool _isThinking = false;
  ApiException? _currentError;
  final List<AiModel> _availableModels = [];

  bool cancelStreamingCalled = false;
  bool retryLastPromptCalled = false;
  bool createNewChatCalled = false;
  bool sendPromptCalled = false;
  bool generateTitleCalled = false;
  bool applyApiConfigCalled = false;
  String? lastSentPrompt;
  List<File>? lastSentImages;

  void setMessages(List<ChatMessage> messages) {
    _messages = messages;
  }

  void setCurrentChat(Chat? chat) {
    _currentChat = chat;
  }

  void setIsStreaming(bool value) {
    _isStreaming = value;
  }

  void setIsThinking(bool value) {
    _isThinking = value;
  }

  void setCurrentError(ApiException? error) {
    _currentError = error;
  }

  void triggerNotifyListeners() {
    notifyListeners();
  }

  @override
  List<ChatMessage> get messages => _messages;

  @override
  Chat? get currentChat => _currentChat;

  @override
  bool get isCurrentChatStreaming => _isStreaming;

  @override
  bool get isCurrentChatThinking => _isThinking;

  @override
  ApiException? get currentChatError => _currentError;

  @override
  void cancelCurrentStreaming() {
    cancelStreamingCalled = true;
  }

  @override
  Future<void> retryLastPrompt() async {
    retryLastPromptCalled = true;
  }

  @override
  Future<List<AiModel>> fetchAvailableModels({
    bool forceRefresh = false,
  }) async {
    return _availableModels;
  }

  @override
  Future<void> createNewChat(AiModel model) async {
    createNewChatCalled = true;
    _currentChat = createTestChat('new-chat-id');
  }

  @override
  Future<void> sendPrompt(String prompt, {List<File>? images}) async {
    sendPromptCalled = true;
    lastSentPrompt = prompt;
    lastSentImages = images;
  }

  @override
  Future<void> generateTitleForChat(Chat chat, String firstMessage) async {
    generateTitleCalled = true;
  }

  @override
  String? get lastSelectedModel =>
      Hive.box('settings').get(SettingsKeys.selectedModel) as String?;

  @override
  void rememberSelectedModel(String? model) {
    if (model == null) {
      Hive.box('settings').delete(SettingsKeys.selectedModel);
    } else {
      Hive.box('settings').put(SettingsKeys.selectedModel, model);
    }
  }

  @override
  bool get hasApiConfig =>
      (Hive.box('settings').get(SettingsKeys.apiBaseUrl) as String? ?? '')
          .isNotEmpty;

  @override
  Future<void> applyApiConfig({
    required String baseUrl,
    required String apiKey,
  }) async {
    applyApiConfigCalled = true;
    await Hive.box('settings').put(SettingsKeys.apiBaseUrl, baseUrl);
    await Hive.box('settings').put(SettingsKeys.apiKey, apiKey);
  }

  @override
  void updateLocalizations(AppLocalizations localizations) {}

  // Unused ChatProvider methods - stub implementations
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakePermissionService implements PermissionService {
  bool shouldGrantPermission = true;
  bool permissionRequested = false;

  @override
  Future<bool> requestPhotoPermission({VoidCallback? onDenied}) async {
    permissionRequested = true;
    if (!shouldGrantPermission) {
      onDenied?.call();
    }
    return shouldGrantPermission;
  }
}

class FakeImageService implements ImageService {
  List<File> deletedImages = [];
  File? compressedFile;

  @override
  Future<File?> compressAndSave(String sourcePath, {int quality = 10}) async {
    return compressedFile;
  }

  @override
  Future<void> deleteImage(File imageFile) async {
    deletedImages.add(imageFile);
  }

  @override
  Future<void> deleteImages(List<File> imageFiles) async {
    deletedImages.addAll(imageFiles);
  }

  @override
  Future<Directory> getImagesDirectory() async {
    return Directory.systemTemp;
  }
}

class FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return path.join(Directory.current.path, 'test', 'assets');
  }
}
