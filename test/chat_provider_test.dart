import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:reins/Constants/constants.dart';
import 'package:reins/Models/ai_model.dart';
import 'package:reins/Models/api_config.dart';
import 'package:reins/Models/chat.dart';
import 'package:reins/Models/chat_message.dart';
import 'package:reins/Providers/chat_provider.dart';
import 'package:reins/Services/database_service.dart';
import 'package:reins/Services/model_client.dart';

/// The file this file works with.
///
/// Every test file that touches a database needs a file of its own, because
/// the test runner runs the files at the same time.
const String _databaseFileName = 'provider_test.db';


void main() async {
  // The provider dismisses the keyboard when it opens a chat.
  TestWidgetsFlutterBinding.ensureInitialized();

  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  PathProviderPlatform.instance = FakePathProviderPlatform();
  await PathManager.initialize();

  final assetsPath = path.join(Directory.current.path, 'test', 'assets');

  // A dedicated directory, so that this file does not fight over the same
  // Hive box as the other tests that run in parallel.
  final hivePath = path.join(assetsPath, 'provider_test');

  late DatabaseService databaseService;
  late FakeModelClient client;

  setUpAll(() async {
    Directory(hivePath).createSync(recursive: true);

    Hive.init(hivePath);
    await Hive.openBox('settings');
    await Hive.box('settings').put(SettingsKeys.apiBaseUrl, 'https://api.example.com/v1');
  });

  setUp(() async {
    client = FakeModelClient();
    databaseService = DatabaseService(fileName: _databaseFileName);

    // The provider opens the database under its production file name, so the
    // file is removed beforehand to start every test with an empty chat list.
    final databasePath = path.join(await getDatabasesPath(), _databaseFileName);
    await databaseFactoryFfi.deleteDatabase(databasePath);
  });

  tearDown(() async {
    await databaseService.close();
  });

  tearDownAll(() async {
    await Hive.close();
  });

  /// Builds a provider and waits until it finished loading the chats.
  Future<ChatProvider> createProvider() async {
    final provider = ChatProvider(client: client, databaseService: databaseService);

    // The constructor starts the initialization without awaiting it.
    await Future<void>.delayed(const Duration(milliseconds: 200));

    return provider;
  }

  group('a long chat', () {
    /// Fills a chat with messages.
    ///
    /// Every message gets its own time, so the order of the messages is
    /// unambiguous.
    Future<void> seedMessages(Chat chat, int count) async {
      final base = DateTime.fromMillisecondsSinceEpoch(1700000000000);

      for (var index = 0; index < count; index++) {
        await databaseService.addMessage(
          ChatMessage(
            'message $index',
            role: index.isEven ? ChatMessageRole.user : ChatMessageRole.assistant,
            createdAt: base.add(Duration(milliseconds: index)),
          ),
          chat: chat,
        );
      }
    }

    /// Opens the current chat again, so that it reads its messages.
    Future<void> reopenCurrentChat(ChatProvider provider) async {
      provider.destinationChatSelected(1);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }

    test('only holds its last messages', () async {
      final provider = await createProvider();

      await provider.createNewChat(AiModel(id: 'gpt-4o-mini'));
      final chat = provider.currentChat!;

      await seedMessages(chat, 120);

      await reopenCurrentChat(provider);

      expect(provider.messages.length, 50);
      expect(provider.messages.first.content, 'message 70');
      expect(provider.messages.last.content, 'message 119');
      expect(provider.hasOlderMessages, isTrue);

      provider.dispose();
    });

    test('loads the older messages when they are asked for', () async {
      final provider = await createProvider();

      await provider.createNewChat(AiModel(id: 'gpt-4o-mini'));
      final chat = provider.currentChat!;

      await seedMessages(chat, 120);

      await reopenCurrentChat(provider);

      await provider.loadOlderMessages();

      expect(provider.messages.length, 100);
      expect(provider.messages.first.content, 'message 20');
      expect(provider.hasOlderMessages, isTrue);

      await provider.loadOlderMessages();

      expect(provider.messages.length, 120);
      expect(provider.messages.first.content, 'message 0');
      expect(provider.hasOlderMessages, isFalse);

      // There is nothing left to load.
      await provider.loadOlderMessages();

      expect(provider.messages.length, 120);

      provider.dispose();
    });

    test('holds every message of the chat in the request', () async {
      final provider = await createProvider();

      await provider.createNewChat(AiModel(id: 'gpt-4o-mini'));
      final chat = provider.currentChat!;

      await seedMessages(chat, 120);

      await reopenCurrentChat(provider);

      await provider.sendPrompt('Hello');

      // The model needs the whole conversation, not only the messages that
      // are on the screen.
      final history = client.requestedHistories.single;

      expect(history.length, 121);
      expect(history.first.content, 'message 0');
      expect(history.last.content, 'Hello');

      provider.dispose();
    });

    test('reads a message that carries the time of its neighbour once', () async {
      final provider = await createProvider();

      await provider.createNewChat(AiModel(id: 'gpt-4o-mini'));
      final chat = provider.currentChat!;

      // Two messages that share their time must not be lost or repeated.
      final base = DateTime.fromMillisecondsSinceEpoch(1700000000000);
      for (var index = 0; index < 60; index++) {
        await databaseService.addMessage(
          ChatMessage(
            'message $index',
            role: ChatMessageRole.user,
            createdAt: base.add(Duration(milliseconds: index ~/ 2)),
          ),
          chat: chat,
        );
      }

      await reopenCurrentChat(provider);

      var guard = 0;

      while (provider.hasOlderMessages && guard < 10) {
        await provider.loadOlderMessages();
        guard++;
      }

      expect(provider.messages.length, 60);
      expect(
        provider.messages.map((message) => message.content).toSet().length,
        60,
      );

      provider.dispose();
    });
  });

  group('deleteCurrentChat', () {
    test('notifies the listeners after the chat was removed', () async {
      final provider = await createProvider();

      await provider.createNewChat(AiModel(id: 'gpt-4o-mini'));

      // The chat count as it was seen by the listener at notification time.
      final chatCounts = <int>[];
      provider.addListener(() => chatCounts.add(provider.chats.length));

      await provider.deleteCurrentChat();

      expect(provider.chats, isEmpty);
      expect(provider.currentChat, isNull);

      // Without a notification after the removal the drawer would keep
      // showing the deleted chat.
      expect(chatCounts, isNotEmpty);
      expect(chatCounts.last, 0);

      provider.dispose();
    });

    test('does nothing when no chat is selected', () async {
      final provider = await createProvider();

      await provider.deleteCurrentChat();

      expect(provider.currentChat, isNull);

      provider.dispose();
    });
  });

  group('actions without a selected chat', () {
    test('sending a prompt does not throw', () async {
      final provider = await createProvider();

      await provider.sendPrompt('Hello');

      expect(provider.messages, isEmpty);

      provider.dispose();
    });

    test('retrying the last prompt does not throw', () async {
      final provider = await createProvider();

      await provider.retryLastPrompt();

      provider.dispose();
    });

    test('regenerating a message does not throw', () async {
      final provider = await createProvider();

      await provider.regenerateMessage(ChatMessage('Hello', role: ChatMessageRole.assistant));

      provider.dispose();
    });
  });

  group('sendPrompt', () {
    test('the request keeps the history of its own chat after a switch', () async {
      final provider = await createProvider();

      await provider.createNewChat(AiModel(id: 'gpt-4o-mini'));

      final sending = provider.sendPrompt('Hello');

      // The user leaves the chat while the prompt is being saved.
      provider.destinationChatSelected(0);

      await sending;

      expect(provider.currentChat, isNull);
      expect(
        client.requestedHistories.single.map((message) => message.content),
        ['Hello'],
      );

      provider.dispose();
    });

    test('an answer that arrives after the chat was deleted is not saved', () async {
      final controller = StreamController<ChatMessage>();
      client.response = controller.stream;

      final provider = await createProvider();
      await provider.createNewChat(AiModel(id: 'gpt-4o-mini'));

      final chat = provider.currentChat!;

      final sending = provider.sendPrompt('Hello');
      await Future<void>.delayed(const Duration(milliseconds: 100));

      controller.add(ChatMessage('First part', role: ChatMessageRole.assistant));
      await Future<void>.delayed(const Duration(milliseconds: 100));

      await provider.deleteCurrentChat();

      controller.add(ChatMessage('Second part', role: ChatMessageRole.assistant));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await controller.close();

      await sending;

      expect(await databaseService.getMessages(chat.id), isEmpty);

      provider.dispose();
    });

    test('the title is written to the chat it was generated for', () async {
      final provider = await createProvider();

      await provider.createNewChat(AiModel(id: 'gpt-4o-mini'));
      final firstChat = provider.currentChat!;

      await provider.createNewChat(AiModel(id: 'gpt-4o-mini'));

      await provider.generateTitleForChat(firstChat, 'Hello');

      expect((await databaseService.getChat(firstChat.id))!.title, 'Short title');
      expect(
        (await databaseService.getChat(provider.currentChat!.id))!.title,
        'New Chat',
      );

      provider.dispose();
    });
  });

  group('dispose', () {
    test('detaches the settings listener', () async {
      final provider = await createProvider();

      provider.dispose();

      // Writing to the settings must not reach the disposed provider.
      await Hive.box('settings').put(SettingsKeys.apiKey, 'sk-changed');

      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
  });
}

class FakeModelClient implements ModelClient {
  ApiConfig _config = const ApiConfig(baseUrl: 'https://api.example.com/v1', apiKey: '');

  /// The message lists the client received, in call order.
  final List<List<ChatMessage>> requestedHistories = [];

  /// The answer a chat request yields; an empty stream by default.
  Stream<ChatMessage>? response;

  @override
  ApiConfig get config => _config;

  @override
  set config(ApiConfig value) => _config = value;

  @override
  Future<List<AiModel>> listModels() async => const [];

  @override
  Stream<ChatMessage> chatStream(List<ChatMessage> messages, {required Chat chat}) {
    requestedHistories.add(List<ChatMessage>.of(messages));

    // The title request is the only one sent with the title system prompt.
    if (GenerateTitleConstants.isTitlePrompt(chat.systemPrompt)) {
      return Stream.value(ChatMessage('Short title', role: ChatMessageRole.assistant));
    }

    return response ?? const Stream<ChatMessage>.empty();
  }
}

class FakePathProviderPlatform extends Fake with MockPlatformInterfaceMixin implements PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return path.join(Directory.current.path, 'test', 'assets');
  }
}
