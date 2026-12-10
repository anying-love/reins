import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reins/Constants/constants.dart';
import 'package:reins/Models/chat.dart';
import 'package:reins/Models/chat_message.dart';
import 'package:reins/Services/database_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as path;

import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'test_fixtures.dart';

void main() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  PathProviderPlatform.instance = FakePathProviderPlatform();
  await PathManager.initialize();

  final databasePath = path.join(await getDatabasesPath(), 'test_database.db');
  await databaseFactoryFfi.deleteDatabase(databasePath);

  final service = DatabaseService();
  await service.open('test_database.db');

  const model = "gpt-4o-mini";

  final assetsPath = path.join(Directory.current.path, 'test', 'assets');
  final imageFile = ensureImageFixture(name: 'database_image.png');

  test("Test database open", () async {
    await service.open('test_database.db');
  });

  test("Test database create chat", () async {
    final chat = await service.createChat(model);

    expect(chat.id, isNotEmpty);
    expect(chat.model, model);
    expect(chat.title, "New Chat");
    expect(chat.systemPrompt, isNull);
    expect(chat.options.toJson(), ChatOptions().toJson());
  });

  test("Test database get chat", () async {
    final chat = await service.createChat(model);

    final retrievedChat = (await service.getChat(chat.id))!;
    expect(retrievedChat.id, chat.id);
    expect(retrievedChat.model, chat.model);
    expect(retrievedChat.title, chat.title);
    expect(retrievedChat.systemPrompt, chat.systemPrompt);
    expect(retrievedChat.options.toJson(), chat.options.toJson());
  });

  test("Test database update chat title", () async {
    final chat = await service.createChat(model);

    await service.updateChat(chat, newModel: "gpt-4o");

    final updatedChat = (await service.getChat(chat.id))!;
    expect(updatedChat.model, "gpt-4o");
    expect(updatedChat.title, "New Chat");
    expect(updatedChat.systemPrompt, isNull);
    expect(chat.options.toJson(), ChatOptions().toJson());
  });

  test('Test database update chat system prompt', () async {
    const systemPrompt =
        "You are Mario from super mario bros, acting as an assistant.";

    final chat = await service.createChat(model);

    await service.updateChat(
      chat,
      newSystemPrompt: systemPrompt,
    );

    final updatedChat = (await service.getChat(chat.id))!;
    expect(updatedChat.model, model);
    expect(updatedChat.title, "New Chat");
    expect(updatedChat.systemPrompt, systemPrompt);
    expect(chat.options.toJson(), ChatOptions().toJson());

    await service.updateChat(updatedChat, newSystemPrompt: null);
  });

  test('Test database update chat options', () async {
    final chat = await service.createChat(model);

    await service.updateChat(
      chat,
      newOptions: ChatOptions(
        temperature: 0.1,
        seed: 1,
        maxTokens: 256,
        topP: 0.5,
      ),
    );

    final updatedChat = (await service.getChat(chat.id))!;
    expect(updatedChat.model, model);
    expect(updatedChat.title, "New Chat");
    expect(updatedChat.systemPrompt, isNull);
    expect(updatedChat.options.temperature, 0.1);
    expect(updatedChat.options.seed, 1);
    expect(updatedChat.options.maxTokens, 256);
    expect(updatedChat.options.topP, 0.5);
  });

  test("Test database delete chat", () async {
    final chat = await service.createChat(model);

    await service.deleteChat(chat.id);

    expect(await service.getChat(chat.id), isNull);
  });

  test('Test database delete chat with images', () async {
    List<File> images = [];
    for (var i = 0; i < 10; i++) {
      final image = File(path.join(assetsPath, 'images', 'copy$i.png'));
      await imageFile.copy(image.path);

      images.add(image);
    }

    final chat = await service.createChat(model);

    for (final image in images) {
      await service.addMessage(
        ChatMessage(
          "Hello, this is a test message.",
          images: [image],
          role: ChatMessageRole.user,
        ),
        chat: chat,
      );
    }

    await service.deleteChat(chat.id);

    expect(await service.getChat(chat.id), isNull);
    // Wait for the images to be deleted
    await Future.delayed(Duration(seconds: 1));
    for (final image in images) {
      expect(await image.exists(), isFalse);
    }
  });

  test("Test database get all chats", () async {
    final chat = await service.createChat(model);
    final chats = await service.getAllChats();

    expect(chats.any((c) => c.id == chat.id), isTrue);

    // The list is ordered by the last activity, so the chat is looked up
    // by id instead of relying on its position.
    final retrievedChat = chats.firstWhere((c) => c.id == chat.id);
    expect(retrievedChat.id, isNotEmpty);
    expect(retrievedChat.model, model);
    expect(retrievedChat.title, "New Chat");
    expect(retrievedChat.systemPrompt, isNull);
    expect(retrievedChat.options.toJson(), ChatOptions().toJson());
  }, retry: 5);

  test("Test database add message", () async {
    final chat = await service.createChat(model);
    final message = ChatMessage(
      "Hello, this is a test message.",
      role: ChatMessageRole.user,
    );

    await service.addMessage(message, chat: chat);

    final messages = await service.getMessages(chat.id);
    expect(messages.length, 1);
    expect(messages.first.id, message.id);
    expect(messages.first.content, message.content);
    expect(messages.first.role, message.role);
  });

  test('Test database add message with images', () async {
    final chat = await service.createChat(model);
    final message = ChatMessage(
      "Hello, this is a test message.",
      images: [imageFile],
      role: ChatMessageRole.user,
    );

    await service.addMessage(message, chat: chat);

    final messages = await service.getMessages(chat.id);
    expect(messages.length, 1);
    expect(messages.first.id, message.id);
    expect(messages.first.content, message.content);
    expect(messages.first.images!.first.path, message.images!.first.path);
    expect(messages.first.role, message.role);
  });

  test("Test database get message", () async {
    final chat = await service.createChat(model);
    final message = ChatMessage(
      "Hello, this is a test message.",
      role: ChatMessageRole.user,
    );

    await service.addMessage(message, chat: chat);

    final retrievedMessage = await service.getMessage(message.id);
    expect(retrievedMessage, isNotNull);
    expect(retrievedMessage!.id, message.id);
    expect(retrievedMessage.content, message.content);
    expect(retrievedMessage.role, message.role);
  });

  test('Test database get message with images', () async {
    final chat = await service.createChat(model);
    final message = ChatMessage(
      "Hello, this is a test message.",
      images: [imageFile],
      role: ChatMessageRole.user,
    );

    await service.addMessage(message, chat: chat);

    final retrievedMessage = await service.getMessage(message.id);
    expect(retrievedMessage, isNotNull);
    expect(retrievedMessage!.id, message.id);
    expect(retrievedMessage.content, message.content);
    expect(retrievedMessage.images!.first.path, message.images!.first.path);
    expect(retrievedMessage.role, message.role);
  });

  test('Test database update message', () async {
    final chat = await service.createChat(model);

    final message = ChatMessage("Message", role: ChatMessageRole.user);
    await service.addMessage(message, chat: chat);

    await service.updateMessage(message, newContent: "Updated message");
    final retrievedMessage = (await service.getMessage(message.id))!;

    expect(retrievedMessage, isNotNull);
    expect(retrievedMessage.id, message.id);
    expect(retrievedMessage.content, 'Updated message');
    expect(retrievedMessage.role, message.role);
  });

  test('Test database delete message', () async {
    final chat = await service.createChat(model);
    final message = ChatMessage(
      "Hello, this is a test message.",
      role: ChatMessageRole.user,
    );

    await service.addMessage(message, chat: chat);
    expect(await service.getMessage(message.id), isNotNull);

    await service.deleteMessage(message.id);
    expect(await service.getMessage(message.id), isNull);
  });

  test('Test database delete message with images', () async {
    // The copy must not reuse the fixture name, otherwise the copy would
    // overwrite the fixture the other cases read from.
    final testImagePath = path.join(assetsPath, 'images', 'temp_message_image.png');
    await imageFile.copy(testImagePath);
    final testImageFile = File(testImagePath);

    final chat = await service.createChat(model);
    final message = ChatMessage(
      "Hello, this is a test message.",
      images: [testImageFile],
      role: ChatMessageRole.user,
    );

    await service.addMessage(message, chat: chat);
    expect(await service.getMessage(message.id), isNotNull);

    await service.deleteMessage(message.id);
    expect(await service.getMessage(message.id), isNull);

    // Wait for the image to be deleted
    await Future.delayed(Duration(seconds: 1));
    expect(await testImageFile.exists(), isFalse);
  });

  test("Test database get messages", () async {
    final chat = await service.createChat(model);
    final message = ChatMessage(
      "Hello, this is a test message.",
      role: ChatMessageRole.user,
    );

    await service.addMessage(message, chat: chat);

    final messages = await service.getMessages(chat.id);
    expect(messages.length, 1);
    expect(messages.first.id, message.id);
    expect(messages.first.content, message.content);
    expect(messages.first.role, message.role);
  });

  test("Test database delete messages", () async {
    final chat = await service.createChat(model);
    final message = ChatMessage(
      "Hello, this is a test message.",
      role: ChatMessageRole.user,
    );

    await service.addMessage(message, chat: chat);
    expect(await service.getMessage(message.id), isNotNull);

    await service.deleteMessages([message]);
    expect(await service.getMessage(message.id), isNull);
  });

  test('Test database delete messages with images', () async {
    List<File> images = [];
    for (var i = 0; i < 10; i++) {
      final image = File(path.join(assetsPath, 'images', 'copy$i.png'));
      await imageFile.copy(image.path);

      images.add(image);
    }

    final chat = await service.createChat(model);

    List<ChatMessage> messages = [];
    for (final image in images) {
      final message = ChatMessage(
        "Hello, this is a test message.",
        images: [image],
        role: ChatMessageRole.user,
      );
      await service.addMessage(message, chat: chat);
      messages.add(message);
    }

    await service.deleteMessages(messages);

    for (final message in messages) {
      expect(await service.getMessage(message.id), isNull);
    }

    // Wait for the images to be deleted
    await Future.delayed(Duration(seconds: 1));
    for (final image in images) {
      expect(await image.exists(), isFalse);
    }
  });

  test('Test database loads a chat whose options are corrupted', () async {
    final chat = await service.createChat(model);

    final raw = await databaseFactoryFfi.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(singleInstance: true),
    );

    await raw.update(
      'chats',
      {'options': 'not json'},
      where: 'chat_id = ?',
      whereArgs: [chat.id],
    );

    // A corrupted row must not prevent the chat from being loaded.
    final loaded = (await service.getChat(chat.id))!;
    expect(loaded.id, chat.id);
    expect(loaded.options.toJson(), ChatOptions().toJson());
  });

  test('Test database drops a cleanup job that cannot be parsed', () async {
    final chat = await service.createChat(model);

    final raw = await databaseFactoryFfi.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(singleInstance: true),
    );

    await raw.insert('cleanup_jobs', {'image_paths': 'not json'});

    await service.deleteChat(chat.id);

    // The cleanup runs in the background.
    await Future.delayed(Duration(seconds: 1));

    final jobs = await raw.query('cleanup_jobs');
    expect(jobs, isEmpty);
  });
}

class FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return path.join(Directory.current.path, 'test', 'assets');
  }
}
