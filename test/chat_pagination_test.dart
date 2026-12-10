import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:reins/Constants/constants.dart';
import 'package:reins/Models/chat.dart';
import 'package:reins/Models/chat_message.dart';
import 'package:reins/Services/database_service.dart';

void main() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  PathProviderPlatform.instance = FakePathProviderPlatform();
  await PathManager.initialize();

  late DatabaseService service;
  late Chat chat;

  setUpAll(() async {
    // A database of its own, so that this file does not fight over the same
    // file as the tests that use the production name.
    final databasePath = path.join(await getDatabasesPath(), 'pagination_test.db');
    await databaseFactoryFfi.deleteDatabase(databasePath);
  });

  setUp(() async {
    service = DatabaseService();
    await service.open('pagination_test.db');

    chat = await service.createChat('gpt-4o-mini');
  });

  tearDown(() async {
    await service.close();
  });

  /// Fills the chat with messages.
  ///
  /// Every message gets its own time, so the order of the messages is
  /// unambiguous.
  Future<void> seedMessages(int count, {bool sharedTimes = false}) async {
    final base = DateTime.fromMillisecondsSinceEpoch(1700000000000);

    for (var index = 0; index < count; index++) {
      await service.addMessage(
        ChatMessage(
          'message $index',
          role: index.isEven ? ChatMessageRole.user : ChatMessageRole.assistant,
          createdAt: base.add(Duration(milliseconds: sharedTimes ? index ~/ 2 : index)),
        ),
        chat: chat,
      );
    }
  }

  group('the messages of a long chat', () {
    test('the newest page reads from the oldest to the newest message', () async {
      await seedMessages(120);

      final page = await service.getNewestMessages(chat.id, limit: 50);

      expect(page.length, 50);
      expect(page.first.content, 'message 70');
      expect(page.last.content, 'message 119');
    });

    test('the page before a message holds the older ones', () async {
      await seedMessages(120);

      final newest = await service.getNewestMessages(chat.id, limit: 50);
      final oldest = newest.first;

      final page = await service.getMessagesBefore(
        chat.id,
        beforeTimestamp: oldest.createdAt.millisecondsSinceEpoch,
        beforeId: oldest.id,
        limit: 50,
      );

      expect(page.length, 50);
      expect(page.first.content, 'message 20');
      expect(page.last.content, 'message 69');
    });

    test('the pages of a chat cover every message once', () async {
      await seedMessages(120);

      var page = await service.getNewestMessages(chat.id, limit: 50);
      final contents = <String>[...page.map((message) => message.content)];

      var oldest = page.first;
      page = await service.getMessagesBefore(
        chat.id,
        beforeTimestamp: oldest.createdAt.millisecondsSinceEpoch,
        beforeId: oldest.id,
        limit: 50,
      );

      oldest = page.first;
      final last = await service.getMessagesBefore(
        chat.id,
        beforeTimestamp: oldest.createdAt.millisecondsSinceEpoch,
        beforeId: oldest.id,
        limit: 50,
      );

      contents.addAll(page.map((message) => message.content));
      contents.addAll(last.map((message) => message.content));

      expect(contents.length, 120);
      expect(contents.toSet().length, 120);
    });

    test('a message that shares its time is read once', () async {
      await seedMessages(60, sharedTimes: true);

      var page = await service.getNewestMessages(chat.id, limit: 50);
      final contents = <String>[...page.map((message) => message.content)];

      var oldest = page.first;
      page = await service.getMessagesBefore(
        chat.id,
        beforeTimestamp: oldest.createdAt.millisecondsSinceEpoch,
        beforeId: oldest.id,
        limit: 50,
      );

      contents.addAll(page.map((message) => message.content));

      expect(contents.length, 60);
      expect(contents.toSet().length, 60);
    });

    test('the whole conversation reads every message', () async {
      await seedMessages(120);

      final messages = await service.getMessages(chat.id);

      expect(messages.length, 120);
      expect(messages.first.content, 'message 0');
      expect(messages.last.content, 'message 119');
    });

    test('the messages of another chat stay out of the page', () async {
      await seedMessages(10);

      final other = await service.createChat('gpt-4o-mini');
      await service.addMessage(
        ChatMessage('other message', role: ChatMessageRole.user),
        chat: other,
      );

      final page = await service.getNewestMessages(chat.id, limit: 50);

      expect(page.length, 10);
      expect(
        page.where((message) => message.content == 'other message'),
        isEmpty,
      );
    });
  });
}

class FakePathProviderPlatform extends Fake with MockPlatformInterfaceMixin implements PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return path.join(Directory.current.path, 'test', 'assets');
  }
}
