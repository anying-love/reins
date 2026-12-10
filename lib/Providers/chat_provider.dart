import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:reins/Constants/constants.dart';
import 'package:reins/Models/ai_model.dart';
import 'package:reins/Models/api_config.dart';
import 'package:reins/Models/api_exception.dart';
import 'package:reins/Models/chat.dart';
import 'package:reins/Models/chat_message.dart';
import 'package:reins/Services/database_service.dart';
import 'package:reins/Services/model_client.dart';
import 'package:reins/Utils/api_config_reader.dart';
import 'package:reins/Utils/chat_title.dart';
import 'package:reins/Utils/message_language.dart';
import 'package:reins/l10n/app_localizations.dart';

/// A signal that the content of the answer that is streaming changed.
///
/// It is a notifier of its own, so a token only rebuilds the bubble that is
/// growing. The page, the chat history in the drawer and the other bubbles
/// are not touched by it.
class StreamingContentSignal extends ChangeNotifier {
  /// Tells the listeners that the content changed.
  void signal() => notifyListeners();
}

class ChatProvider extends ChangeNotifier {
  final ModelClient _client;
  final DatabaseService _databaseService;

  /// Active localizations, used for the few strings this layer owns.
  AppLocalizations? _localizations;

  /// Supplies the active localizations.
  void updateLocalizations(AppLocalizations localizations) {
    _localizations = localizations;
  }

  List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => _messages;

  /// The number of messages a long chat loads at once.
  static const int _messagePageSize = 50;

  /// Whether the chat holds messages that are not on the screen yet.
  bool _hasOlderMessages = false;

  /// Whether the older messages are being loaded right now.
  bool _loadingOlderMessages = false;

  List<Chat> _chats = [];
  List<Chat> get chats => _chats;

  int _currentChatIndex = -1;
  int get selectedDestination => _currentChatIndex + 1;

  Chat? get currentChat =>
      _currentChatIndex == -1 ? null : _chats[_currentChatIndex];

  final Map<String, ChatMessage?> _activeChatStreams = {};

  bool get isCurrentChatStreaming =>
      _activeChatStreams.containsKey(currentChat?.id);

  bool get isCurrentChatThinking =>
      currentChat != null &&
      _activeChatStreams.containsKey(currentChat?.id) &&
      _activeChatStreams[currentChat?.id] == null;

  /// A map of chat errors, indexed by chat ID.
  final Map<String, ApiException> _chatErrors = {};

  /// The signal that the content of the streaming answer changed.
  final StreamingContentSignal _streamingContent = StreamingContentSignal();

  /// The signal that the content of the streaming answer changed.
  ///
  /// The bubble of the streaming message listens to it, so a token only
  /// rebuilds that bubble.
  Listenable get streamingContent => _streamingContent;

  /// The id of the message that is streaming right now.
  ///
  /// It is `null` while the model is still thinking and after the answer is
  /// complete.
  String? get streamingMessageId {
    final message = _activeChatStreams[currentChat?.id];
    return message?.id;
  }

  /// The shortest time between two updates of the streaming content.
  ///
  /// The content of an answer arrives token by token. Rebuilding the bubble
  /// for every token costs more than the answer itself, and an update that
  /// happens more often than the screen can show is not seen anyway.
  static const Duration _minStreamUpdateInterval = Duration(milliseconds: 50);

  /// The longest time between two updates, reached by a long answer.
  static const Duration _maxStreamUpdateInterval = Duration(milliseconds: 150);

  /// The length of an answer below which the update stays at its fastest.
  static const int _shortAnswerLength = 2000;

  /// The length of an answer at which the update reaches its slowest.
  static const int _longAnswerLength = 20000;

  /// The shortest time between two updates of an answer of [length] characters.
  ///
  /// One update re-parses and re-lays out the whole answer, so its cost grows
  /// with the length. A short answer keeps the fast interval; a long one
  /// updates less often, which the eye does not notice but the frame budget
  /// does.
  @visibleForTesting
  static Duration streamUpdateIntervalFor(int length) {
    if (length <= _shortAnswerLength) return _minStreamUpdateInterval;
    if (length >= _longAnswerLength) return _maxStreamUpdateInterval;

    final ratio =
        (length - _shortAnswerLength) / (_longAnswerLength - _shortAnswerLength);
    final milliseconds = _minStreamUpdateInterval.inMilliseconds +
        ratio *
            (_maxStreamUpdateInterval.inMilliseconds -
                _minStreamUpdateInterval.inMilliseconds);

    return Duration(milliseconds: milliseconds.round());
  }

  /// The time of the last update of the streaming content.
  DateTime _lastStreamUpdate = DateTime.fromMillisecondsSinceEpoch(0);

  /// Writes the answer so far into [message] and tells its bubble, at most
  /// once per [_streamUpdateInterval].
  ///
  /// The content is composed only when it is actually shown: rebuilding the
  /// whole answer string on every token is quadratic in the length of the
  /// answer, and most of those strings are never displayed.
  void _publishStreamingContent(
    ChatMessage message,
    StringBuffer thinking,
    StringBuffer content,
  ) {
    final now = DateTime.now();
    final interval = streamUpdateIntervalFor(
      thinking.length + content.length,
    );

    if (now.difference(_lastStreamUpdate) < interval) return;

    _lastStreamUpdate = now;

    _flushStreamingContent(message, thinking, content);
    _streamingContent.signal();
  }

  /// Writes the current answer into [message] without telling its bubble.
  ///
  /// It runs on the first chunk, at the end of the stream and on cancellation,
  /// so the message always holds the last tokens even when they arrived inside
  /// a throttle window.
  void _flushStreamingContent(
    ChatMessage message,
    StringBuffer thinking,
    StringBuffer content,
  ) {
    message.content = ChatMessage.composeContent(
      thinking.toString(),
      content.toString(),
    );
  }

  /// The current chat error. This is the error associated with the current chat.
  /// If there is no error, this will be `null`.
  ///
  /// This is used to display error messages in the chat view.
  ApiException? get currentChatError => _chatErrors[currentChat?.id];

  /// The models the endpoint exposes, cached until the configuration changes.
  List<AiModel>? _availableModels;

  Future<List<AiModel>>? _availableModelsRequest;
  int? _availableModelsRequestRevision;
  int _modelsConfigRevision = 0;

  /// The error of the last model list request.
  ApiException? _modelsError;
  ApiException? get modelsError => _modelsError;

  /// Emits whenever a new answer starts streaming.
  ///
  /// The chat view uses it to scroll to the newest message once the request
  /// is on its way.
  final StreamController<void> _generationStarts =
      StreamController<void>.broadcast();
  Stream<void> get generationStarts => _generationStarts.stream;

  ChatProvider({
    required ModelClient client,
    required DatabaseService databaseService,
  }) : _client = client,
       _databaseService = databaseService {
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    _applyApiConfig();

    await _databaseService.migrateLegacyDatabaseFile();
    await _databaseService.open(_databaseService.fileName);
    _chats = await _databaseService.getAllChats();
    notifyListeners();

    _prefetchModels();
  }

  void destinationChatSelected(int destination) {
    // A stale tap can arrive after the chat it points at was removed.
    if (destination < 0 || destination > _chats.length) return;

    _currentChatIndex = destination - 1;

    if (destination == 0) {
      _resetChat();
    } else {
      unawaited(_loadCurrentChat());
    }

    notifyListeners();
  }

  void _resetChat() {
    _currentChatIndex = -1;

    _messages.clear();
    _hasOlderMessages = false;

    notifyListeners();
  }

  Future<void> _loadCurrentChat() async {
    final chat = currentChat!;

    // Only the last messages of a long chat are read; the older ones are
    // read when the user scrolls up to them.
    final page = await _databaseService.getNewestMessages(
      chat.id,
      limit: _messagePageSize,
    );

    _messages = page;
    _hasOlderMessages = page.length >= _messagePageSize;

    // Add the streaming message to the chat if it exists
    final streamingMessage = _activeChatStreams[chat.id];
    if (streamingMessage != null) {
      _messages.add(streamingMessage);
    }

    // Unfocus the text field to dismiss the keyboard
    FocusManager.instance.primaryFocus?.unfocus();

    notifyListeners();
  }

  /// Whether the chat holds messages that are not on the screen yet.
  bool get hasOlderMessages => _hasOlderMessages;

  /// Whether the older messages are being loaded right now.
  bool get isLoadingOlderMessages => _loadingOlderMessages;

  /// Loads the messages that come before the ones on the screen.
  ///
  /// A long chat only holds its last messages in memory, so the older ones
  /// are read from the database when the user scrolls up to them.
  Future<void> loadOlderMessages() async {
    if (_loadingOlderMessages || !_hasOlderMessages) return;

    final chat = currentChat;
    if (chat == null || _messages.isEmpty) return;

    _loadingOlderMessages = true;
    notifyListeners();

    try {
      final oldest = _messages.first;

      final page = await _databaseService.getMessagesBefore(
        chat.id,
        beforeTimestamp: oldest.createdAt.millisecondsSinceEpoch,
        beforeId: oldest.id,
        limit: _messagePageSize,
      );

      if (page.isEmpty) {
        _hasOlderMessages = false;
        return;
      }

      _messages.insertAll(0, page);
      _hasOlderMessages = page.length >= _messagePageSize;
    } catch (_) {
      // The scroll path discards this future, so a database error must not
      // escape as an unhandled async error. The page can be retried.
    } finally {
      _loadingOlderMessages = false;
      notifyListeners();
    }
  }

  /// The whole conversation of a chat.
  ///
  /// Only the last messages of a long chat are on the screen, but the model
  /// needs the whole conversation, so the older ones are read from the
  /// database.
  ///
  /// The [window] are the messages that are already in memory. It is passed
  /// in, because the user may leave the chat while the conversation is read.
  Future<List<ChatMessage>> _conversation(
    Chat chat, {
    List<ChatMessage>? window,
  }) async {
    final messages = List<ChatMessage>.of(window ?? _messages);

    if (messages.isEmpty) return messages;

    final oldest = messages.first;

    final older = await _databaseService.getMessagesBefore(
      chat.id,
      beforeTimestamp: oldest.createdAt.millisecondsSinceEpoch,
      beforeId: oldest.id,
    );

    return [...older, ...messages];
  }

  /// The messages of a chat that fit on the screen.
  List<ChatMessage> _windowOf(List<ChatMessage> messages) {
    if (messages.length <= _messagePageSize) return List.of(messages);

    return List.of(messages.sublist(messages.length - _messagePageSize));
  }

  Future<void> createNewChat(AiModel model) async {
    final chat = await _databaseService.createChat(model.id);

    _chats.insert(0, chat);
    _currentChatIndex = 0;

    notifyListeners();
  }

  Future<void> updateCurrentChat({String? newModel, String? newTitle}) async {
    final chat = currentChat;
    if (chat == null) return;

    await updateChat(chat, newModel: newModel, newTitle: newTitle);
  }

  /// Updates the chat with the given parameters.
  Future<void> updateChat(
    Chat chat, {
    String? newModel,
    String? newTitle,
  }) async {
    await _databaseService.updateChat(
      chat,
      newModel: newModel,
      newTitle: newTitle,
    );

    final chatIndex = _chats.indexWhere((c) => c.id == chat.id);

    if (chatIndex != -1) {
      _chats[chatIndex] = (await _databaseService.getChat(chat.id))!;
      notifyListeners();
    } else {
      throw ApiException(errorKey: ApiErrorKey.chatNotFound);
    }
  }

  Future<void> deleteCurrentChat() async {
    final chat = currentChat;
    if (chat == null) return;

    _resetChat();

    _chats.remove(chat);
    _activeChatStreams.remove(chat.id);
    _chatErrors.remove(chat.id);

    await _databaseService.deleteChat(chat.id);

    // The list changed, so the drawer has to be rebuilt; without this the
    // deleted chat stays visible until the next unrelated notification.
    notifyListeners();
  }

  Future<void> sendPrompt(String text, {List<File>? images}) async {
    // Save the chat where the prompt was sent
    final associatedChat = currentChat;
    if (associatedChat == null) return;

    // Create a user prompt message and add it to the chat
    final prompt = ChatMessage(
      text.trim(),
      images: images,
      role: ChatMessageRole.user,
    );
    _messages.add(prompt);

    notifyListeners();

    // The history belongs to this chat. The user can switch chats while the
    // prompt is being saved, so the window is copied before the first await.
    final window = List<ChatMessage>.of(_messages);

    // Save the user prompt to the database
    await _databaseService.addMessage(prompt, chat: associatedChat);

    // The history holds every message of the chat, not only the ones on the
    // screen: the model needs the whole conversation.
    final history = await _conversation(associatedChat, window: window);

    // Initialize the chat stream with the messages in the chat
    await _initializeChatStream(associatedChat, history);
  }

  Future<void> _initializeChatStream(
    Chat associatedChat,
    List<ChatMessage> history,
  ) async {
    // The chat may have been deleted while the prompt was being saved.
    if (!_chats.any((chat) => chat.id == associatedChat.id)) return;

    // Inform the chat view that a generation begins
    _generationStarts.add(null);

    // Clear the active chat streams to cancel the previous stream
    _activeChatStreams.remove(associatedChat.id);

    // Clear the error message associated with the chat
    if (_chatErrors.remove(associatedChat.id) != null) {
      notifyListeners();
      // Wait for a short time to show the user that the error message is cleared
      await Future.delayed(Duration(milliseconds: 250));
    }

    // Update the chat list to show the latest chat at the top
    _moveChatToTop(associatedChat);

    // Add the chat to the active chat streams to show the thinking indicator
    _activeChatStreams[associatedChat.id] = null;
    // Notify the listeners to show the thinking indicator
    notifyListeners();

    // The first update of the answer has to reach the screen right away.
    _lastStreamUpdate = DateTime.fromMillisecondsSinceEpoch(0);

    // Stream the assistant message
    ChatMessage? assistantMessage;

    try {
      assistantMessage = await _streamChatMessage(associatedChat, history);
    } on ApiException catch (error) {
      _chatErrors[associatedChat.id] = error;
    } on SocketException catch (_) {
      _chatErrors[associatedChat.id] = ApiException(errorKey: ApiErrorKey.networkLost);
    } catch (_) {
      _chatErrors[associatedChat.id] = ApiException(errorKey: ApiErrorKey.generic);
    } finally {
      // Remove the chat from the active chat streams
      _activeChatStreams.remove(associatedChat.id);
      notifyListeners();
    }

    // Save the assistant message to the database. A chat that was deleted
    // while the answer streamed must not get its message back.
    if (assistantMessage != null &&
        _chats.any((chat) => chat.id == associatedChat.id)) {
      await _databaseService.addMessage(assistantMessage, chat: associatedChat);
    }
  }

  Future<ChatMessage?> _streamChatMessage(
    Chat associatedChat,
    List<ChatMessage> history,
  ) async {
    if (history.isEmpty) return null;

    final stream = _client.chatStream(history, chat: associatedChat);

    ChatMessage? streamingMessage;
    ChatMessage? receivedMessage;

    // Reasoning arrives as its own delta field on models that support it, so it
    // is accumulated separately from the answer and rendered as a thought block.
    final thinkingBuffer = StringBuffer();
    final contentBuffer = StringBuffer();

    await for (receivedMessage in stream) {
      // If the chat id is not in the active chat streams, it means the stream
      // is cancelled by the user. So, we need to break the loop.
      if (_activeChatStreams.containsKey(associatedChat.id) == false) {
        if (streamingMessage != null) {
          _flushStreamingContent(
            streamingMessage,
            thinkingBuffer,
            contentBuffer,
          );
          streamingMessage.createdAt = DateTime.now();
        }
        return streamingMessage;
      }

      final thinkingChunk = receivedMessage.thinking ?? '';
      final contentChunk = receivedMessage.content;

      // Ignore completely empty initial messages, preventing disruption of the
      // thinking indicator.
      if (thinkingChunk.isEmpty &&
          contentChunk.isEmpty &&
          streamingMessage == null) {
        continue;
      }

      if (thinkingChunk.isNotEmpty) {
        thinkingBuffer.write(thinkingChunk);
      }
      if (contentChunk.isNotEmpty) {
        contentBuffer.write(contentChunk);
      }

      final isFirstChunk = streamingMessage == null;

      if (isFirstChunk) {
        // Keep the first received message to add the content of the following messages
        streamingMessage = receivedMessage;

        // Update the active chat streams key with the message
        // to be able to show the stream in the chat.
        // We also use this when the user switches between chats while streaming.
        _activeChatStreams[associatedChat.id] = streamingMessage;

        // Be sure the user is in the same chat while the initial message is received
        if (associatedChat.id == currentChat?.id) {
          _messages.add(streamingMessage);
        }
      }

      if (isFirstChunk) {
        _flushStreamingContent(streamingMessage, thinkingBuffer, contentBuffer);
        // The bubble appears in the list, so the page has to be rebuilt.
        notifyListeners();
      } else {
        // Only the bubble that grows has to be rebuilt, and only the content
        // that is shown is composed.
        _publishStreamingContent(
          streamingMessage,
          thinkingBuffer,
          contentBuffer,
        );
      }
    }

    // Write the last tokens that arrived inside the throttle window, then
    // stamp the message with the time the stream finished.
    if (streamingMessage != null) {
      _flushStreamingContent(streamingMessage, thinkingBuffer, contentBuffer);
      streamingMessage.createdAt = DateTime.now();
    }

    return streamingMessage;
  }

  Future<void> regenerateMessage(ChatMessage message) async {
    final associatedChat = currentChat;
    if (associatedChat == null) return;

    // The whole conversation is read, because the messages before the
    // regenerated one do not have to be on the screen.
    final conversation = await _conversation(associatedChat);

    final messageIndex = conversation.indexWhere(
      (candidate) => candidate.id == message.id,
    );
    if (messageIndex == -1) return;

    final includeMessage = (message.role == ChatMessageRole.user ? 1 : 0);

    final stayedMessages = conversation.sublist(
      0,
      messageIndex + includeMessage,
    );
    final removeMessages = conversation.sublist(messageIndex + includeMessage);

    _messages = _windowOf(stayedMessages);
    _hasOlderMessages = stayedMessages.length > _messages.length;
    notifyListeners();

    final history = List<ChatMessage>.of(stayedMessages);

    await _databaseService.deleteMessages(removeMessages);

    // Reinitialize the chat stream with the messages in the chat
    await _initializeChatStream(associatedChat, history);
  }

  Future<void> retryLastPrompt() async {
    if (_messages.isEmpty) return;

    final associatedChat = currentChat;
    if (associatedChat == null) return;

    final history = await _conversation(associatedChat);

    if (history.isNotEmpty && history.last.role == ChatMessageRole.assistant) {
      final message = history.removeLast();
      await _databaseService.deleteMessage(message.id);
      _messages.removeWhere((candidate) => candidate.id == message.id);
    }

    // Reinitialize the chat stream with the messages in the chat
    await _initializeChatStream(associatedChat, history);

    notifyListeners();
  }

  Future<void> updateMessage(ChatMessage message, {String? newContent}) async {
    message.content = newContent ?? message.content;
    notifyListeners();

    await _databaseService.updateMessage(message, newContent: newContent);
  }

  Future<void> deleteMessage(ChatMessage message) async {
    await _databaseService.deleteMessage(message.id);

    // If the message is in the chat, remove it from the chat
    if (_messages.remove(message)) {
      notifyListeners();
    }
  }

  void cancelCurrentStreaming() {
    _activeChatStreams.remove(currentChat?.id);
    notifyListeners();
  }

  /// Moves [chat] to the top of the list.
  ///
  /// The selection follows the chat the user is looking at, which is not
  /// necessarily [chat]: the user can switch chats while a prompt is being
  /// saved.
  void _moveChatToTop(Chat chat) {
    final index = _chats.indexWhere((candidate) => candidate.id == chat.id);
    if (index <= 0) return;

    _chats.removeAt(index);
    _chats.insert(0, chat);

    if (_currentChatIndex == index) {
      _currentChatIndex = 0;
    } else if (_currentChatIndex >= 0 && _currentChatIndex < index) {
      _currentChatIndex++;
    }
  }

  /// Fetches the models the endpoint exposes.
  ///
  /// The result is cached; [forceRefresh] bypasses the cache, which is what
  /// the settings page uses after the configuration changed.
  Future<List<AiModel>> fetchAvailableModels({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _availableModels != null) {
      return _availableModels!;
    }

    final pendingRequest = _availableModelsRequest;
    if (pendingRequest != null &&
        _availableModelsRequestRevision == _modelsConfigRevision) {
      return pendingRequest;
    }

    _modelsError = null;
    notifyListeners();

    final revision = _modelsConfigRevision;
    final request = _loadAvailableModels(revision);
    _availableModelsRequest = request;
    _availableModelsRequestRevision = revision;

    try {
      return await request;
    } finally {
      if (identical(_availableModelsRequest, request)) {
        _availableModelsRequest = null;
        _availableModelsRequestRevision = null;
      }
    }
  }

  Future<List<AiModel>> _loadAvailableModels(int revision) async {
    try {
      final models = await _client.listModels();
      if (revision != _modelsConfigRevision) {
        return await fetchAvailableModels(forceRefresh: true);
      }

      _availableModels = models;
      notifyListeners();
      return models;
    } on ApiException catch (error) {
      if (revision != _modelsConfigRevision) {
        return await fetchAvailableModels(forceRefresh: true);
      }

      _modelsError = error;
      notifyListeners();
      rethrow;
    } catch (_) {
      if (revision != _modelsConfigRevision) {
        return await fetchAvailableModels(forceRefresh: true);
      }

      rethrow;
    }
  }

  void _invalidateAvailableModels() {
    _modelsConfigRevision++;
    _availableModels = null;
    _modelsError = null;
  }

  /// Returns metadata for a model from the active endpoint's cached list.
  AiModel? findAvailableModel(String id) {
    final models = _availableModels;
    if (models == null) return null;

    for (final model in models) {
      if (model.id == id) return model;
    }

    return null;
  }

  /// Whether an API address has been configured.
  bool get hasApiConfig => _client.config.baseUrl.isNotEmpty;

  /// The model the user selected last, remembered across restarts.
  String? get lastSelectedModel =>
      Hive.box('settings').get(SettingsKeys.selectedModel) as String?;

  /// Remembers the model the user selected.
  void rememberSelectedModel(String? model) {
    final settingsBox = Hive.box('settings');

    if (model == null) {
      unawaited(settingsBox.delete(SettingsKeys.selectedModel));
    } else {
      unawaited(settingsBox.put(SettingsKeys.selectedModel, model));
    }
  }

  /// Persists the API configuration and applies it to the shared client.
  ///
  /// The configuration is applied synchronously: the settings box listener
  /// only fires on a later event loop turn, and a request issued in between
  /// would still carry the previous address and key.
  Future<void> applyApiConfig({
    required String baseUrl,
    required String apiKey,
  }) async {
    final settingsBox = Hive.box('settings');

    await settingsBox.put(SettingsKeys.apiBaseUrl, baseUrl);
    await settingsBox.put(SettingsKeys.apiKey, apiKey);

    _applyConfig(_readApiConfig());

    // The cached list belongs to the previous endpoint.
    _invalidateAvailableModels();
    notifyListeners();
  }

  void _applyApiConfig() {
    final settingsBox = Hive.box('settings');

    // An address left behind by a version that allowed plaintext http is
    // dropped before it can be used.
    ApiConfigReader.purgeUnusableAddress(settingsBox);

    _applyConfig(_readApiConfig());

    // The listenable is kept so that its listener can be removed again on
    // dispose; a temporary instance would keep its watch subscription alive
    // for the whole lifetime of the process.
    _settingsListenable = settingsBox.listenable(
      keys: [SettingsKeys.apiBaseUrl, SettingsKeys.apiKey],
    );
    _settingsListenable!.addListener(_onApiConfigChanged);
  }

  ValueListenable<Box<dynamic>>? _settingsListenable;

  @override
  void dispose() {
    _settingsListenable?.removeListener(_onApiConfigChanged);
    _settingsListenable = null;
    unawaited(_generationStarts.close());
    _streamingContent.dispose();

    super.dispose();
  }

  void _onApiConfigChanged() {
    final config = _readApiConfig();

    // The change was already applied by [applyApiConfig]; the box listener
    // fires afterwards and must not drop the freshly fetched model list.
    if (config.baseUrl == _appliedBaseUrl && config.apiKey == _appliedApiKey) {
      return;
    }

    _applyConfig(config);

    // The cached list belongs to the previous endpoint.
    _invalidateAvailableModels();
    notifyListeners();

    _prefetchModels();
  }

  void _applyConfig(ApiConfig config) {
    _client.config = config;

    _appliedBaseUrl = config.baseUrl;
    _appliedApiKey = config.apiKey;
  }

  String _appliedBaseUrl = '';
  String _appliedApiKey = '';

  ApiConfig _readApiConfig() {
    return ApiConfigReader.read(Hive.box('settings'));
  }

  /// Pulls the model list in the background once a configuration exists.
  void _prefetchModels() {
    if (!hasApiConfig) return;

    unawaited(
      fetchAvailableModels(forceRefresh: true).catchError((_) => <AiModel>[]),
    );
  }

  /// The chat title arrives token by token, so the writes are throttled to
  /// keep the stream smooth instead of touching the database on every chunk.
  static const Duration _titleWriteInterval = Duration(milliseconds: 400);

  DateTime _lastTitleWrite = DateTime.fromMillisecondsSinceEpoch(0);

  /// Generates a title for [chat] from its first message.
  ///
  /// The title belongs to the chat the message was sent in: the user may
  /// switch chats while the answer streams, so the target is passed in
  /// instead of being read from the current selection.
  ///
  /// The title is a nice-to-have: a failing request must never surface as an
  /// error on top of a conversation that already succeeded, so every failure
  /// leaves the previous title in place.
  Future<void> generateTitleForChat(Chat chat, String firstMessage) async {
    _lastTitleWrite = DateTime.fromMillisecondsSinceEpoch(0);

    // The title has to be written in the language the user wrote in, so
    // the language of the first message decides how the model is asked.
    final language = MessageLanguage.detect(firstMessage);

    // Create a temp chat with necessary system prompt
    final titleChat = Chat(
      model: chat.model,
      systemPrompt: GenerateTitleConstants.systemPromptFor(language),
    );

    final prompt = ChatMessage(
      GenerateTitleConstants.promptFor(language) + firstMessage,
      role: ChatMessageRole.user,
    );

    // Generate a title for the message
    final stream = _client.chatStream([prompt], chat: titleChat);

    var title = '';
    var failed = false;

    try {
      await for (final titleMessage in stream) {
        // Reasoning arrives in its own field, so the model is still thinking.
        if (title.isEmpty && titleMessage.content.isEmpty) {
          await _writeChatTitle(chat, _localizations?.chatTitleGenerating);
          continue;
        }

        title += titleMessage.content;

        // If <think> tag exists, do not stream chat title
        if (title.startsWith("<think>")) {
          await _writeChatTitle(chat, _localizations?.chatTitleGenerating);
        } else {
          await _writeChatTitle(chat, title);
        }
      }
    } catch (_) {
      failed = true;
    }

    // Remove <think> tag and its content
    if (title.startsWith("<think>")) {
      title = title.replaceAll(RegExp(r'<think>.*?</think>', dotAll: true), '');
    }

    final trimmed = title.trim();

    if (trimmed.isEmpty || failed) {
      // The model could not name the chat. The first message names it
      // instead, which keeps the title in the language of the conversation.
      await _writeFallbackTitle(chat, firstMessage);
      return;
    }

    // The chat may have been deleted while its title was generated.
    if (!_chats.any((candidate) => candidate.id == chat.id)) return;

    // Save the title as the chat title
    await _writeChatTitle(chat, trimmed, force: true);
  }

  /// Writes the beginning of the first message as the title of [chat].
  ///
  /// It is the fallback for a title request that failed: an empty title
  /// would leave the chat listed as "New Chat", which is English in every
  /// conversation.
  Future<void> _writeFallbackTitle(Chat chat, String firstMessage) async {
    final fallback = ChatTitle.fromMessage(firstMessage);

    if (fallback.isEmpty) return;

    // The chat may have been deleted while its title was generated.
    if (!_chats.any((candidate) => candidate.id == chat.id)) return;

    await _writeChatTitle(chat, fallback, force: true);
  }

  /// Writes the chat title, throttled so a token-by-token title does not
  /// issue one database write per chunk.
  ///
  /// A `null` [title] means the model is still reasoning and the placeholder
  /// is shown instead; it is skipped when no localizations are available.
  Future<void> _writeChatTitle(
    Chat chat,
    String? title, {
    bool force = false,
  }) async {
    if (title == null) return;

    final now = DateTime.now();
    if (!force && now.difference(_lastTitleWrite) < _titleWriteInterval) return;

    _lastTitleWrite = now;

    await updateChat(chat, newTitle: title);
  }
}
