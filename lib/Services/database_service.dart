import 'dart:async';
import 'dart:io';

import 'package:reins/Constants/constants.dart';
import 'package:reins/Models/chat.dart';
import 'package:reins/Models/chat_message.dart';
import 'package:reins/Utils/stored_images.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import 'package:path/path.dart' as path;

class DatabaseService {
  /// The file name of the chat database.
  static const String databaseFileName = 'reins_chat.db';

  /// The file name of the database this service works with.
  ///
  /// It is the production name. A test that runs next to the production
  /// code asks for a file of its own, so that the two do not fight over
  /// the same database.
  final String fileName;

  /// The file name used before the move to OpenAI-compatible endpoints.
  ///
  /// Kept only so existing installations can carry their chats over; it is
  /// referenced by [migrateLegacyDatabaseFile] and nowhere else.
  static const String legacyDatabaseFileName = 'ollama_chat.db';

  DatabaseService({this.fileName = databaseFileName});

  late Database _db;

  static Future<String> getDatabasesPathForPlatform() async {
    if (Platform.isLinux) {
      return PathManager.instance.documentsDirectory.path;
    } else {
      return await getDatabasesPath();
    }
  }

  /// Moves a database file created by an older version to its current name.
  ///
  /// Does nothing when the current file already exists or when the old one
  /// is absent, so it is safe to call on every start.
  Future<void> migrateLegacyDatabaseFile() async {
    try {
      final directory = await getDatabasesPathForPlatform();

      final legacyFile = File(path.join(directory, legacyDatabaseFileName));
      if (!await legacyFile.exists()) return;

      final currentFile = File(path.join(directory, fileName));
      if (await currentFile.exists()) return;

      await legacyFile.rename(currentFile.path);
    } catch (_) {
      // A failed migration must not prevent the app from starting.
    }
  }

  Future<void> open(String databaseFile) async {
    _db = await openDatabase(
      path.join(await getDatabasesPathForPlatform(), databaseFile),
      version: 1,
      onConfigure: (Database db) async {
        // The messages table declares ON DELETE CASCADE, but SQLite ignores
        // foreign keys unless they are enabled for the connection.
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (Database db, int version) async {
        await db.execute('''CREATE TABLE IF NOT EXISTS chats (
chat_id TEXT PRIMARY KEY,
model TEXT NOT NULL,
chat_title TEXT NOT NULL,
system_prompt TEXT,
options TEXT
) WITHOUT ROWID;''');

        await db.execute('''CREATE TABLE IF NOT EXISTS messages (
message_id TEXT PRIMARY KEY,
chat_id TEXT NOT NULL,
content TEXT NOT NULL,
images TEXT,
role TEXT CHECK(role IN ('user', 'assistant', 'system')) NOT NULL,
timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY (chat_id) REFERENCES chats(chat_id) ON DELETE CASCADE
) WITHOUT ROWID;''');

        // Create cleanup_jobs table
        await db.execute('''CREATE TABLE IF NOT EXISTS cleanup_jobs (
id INTEGER PRIMARY KEY AUTOINCREMENT,
image_paths TEXT NOT NULL
)''');

        // Create trigger to handle image deletion
        await db.execute('''CREATE TRIGGER IF NOT EXISTS delete_images_trigger
AFTER DELETE ON messages
WHEN OLD.images IS NOT NULL
BEGIN
  INSERT INTO cleanup_jobs (image_paths) VALUES (OLD.images);
END;''');
      },
    );
  }

  Future<void> close() async => _db.close();

  // Chat Operations

  Future<Chat> createChat(String model) async {
    final id = Uuid().v4();

    await _db.insert('chats', {
      'chat_id': id,
      'model': model,
      'chat_title': 'New Chat',
      'system_prompt': null,
      'options': null,
    });

    return (await getChat(id))!;
  }

  Future<Chat?> getChat(String chatId) async {
    final List<Map<String, dynamic>> maps = await _db.query(
      'chats',
      where: 'chat_id = ?',
      whereArgs: [chatId],
    );

    if (maps.isEmpty) {
      return null;
    } else {
      return Chat.fromMap(maps.first);
    }
  }

  Future<void> updateChat(
    Chat chat, {
    String? newModel,
    String? newTitle,
    String? newSystemPrompt,
    ChatOptions? newOptions,
  }) async {
    await _db.update(
      'chats',
      {
        'model': newModel ?? chat.model,
        'chat_title': newTitle ?? chat.title,
        'system_prompt': newSystemPrompt ?? chat.systemPrompt,
        'options': newOptions?.toJson() ?? chat.options.toJson(),
      },
      where: 'chat_id = ?',
      whereArgs: [chat.id],
    );
  }

  Future<void> deleteChat(String chatId) async {
    await _db.delete('chats', where: 'chat_id = ?', whereArgs: [chatId]);

    await _db.delete('messages', where: 'chat_id = ?', whereArgs: [chatId]);

    // ? Should we run with Isolate.run?
    unawaited(_cleanupDeletedImages());
  }

  Future<List<Chat>> getAllChats() async {
    final List<Map<String, dynamic>> maps = await _db.rawQuery(
      '''SELECT chats.chat_id, chats.model, chats.chat_title, chats.system_prompt, chats.options, MAX(messages.timestamp) AS last_update
FROM chats
LEFT JOIN messages ON chats.chat_id = messages.chat_id
GROUP BY chats.chat_id
ORDER BY COALESCE(last_update, 0) DESC;''',
    );

    return List.generate(maps.length, (i) {
      return Chat.fromMap(maps[i]);
    });
  }

  // Message Operations

  Future<void> addMessage(ChatMessage message, {required Chat chat}) async {
    await _db.insert('messages', {
      'chat_id': chat.id,
      ...message.toDatabaseMap(),
    });
  }

  Future<ChatMessage?> getMessage(String messageId) async {
    final List<Map<String, dynamic>> maps = await _db.query(
      'messages',
      where: 'message_id = ?',
      whereArgs: [messageId],
    );

    if (maps.isEmpty) {
      return null;
    } else {
      return ChatMessage.fromDatabase(maps.first);
    }
  }

  Future<void> updateMessage(ChatMessage message, {String? newContent}) async {
    await _db.update(
      'messages',
      {'content': newContent ?? message.content},
      where: 'message_id = ?',
      whereArgs: [message.id],
    );
  }

  Future<void> deleteMessage(String messageId) async {
    await _db.delete(
      'messages',
      where: 'message_id = ?',
      whereArgs: [messageId],
    );

    unawaited(_cleanupDeletedImages());
  }

  Future<List<ChatMessage>> getMessages(String chatId) async {
    final List<Map<String, dynamic>> maps = await _db.query(
      'messages',
      where: 'chat_id = ?',
      whereArgs: [chatId],
      orderBy: 'timestamp ASC, message_id ASC',
    );

    return List.generate(maps.length, (i) {
      return ChatMessage.fromDatabase(maps[i]);
    });
  }

  /// The newest messages of a chat.
  ///
  /// The list holds at most [limit] messages and reads from the oldest to
  /// the newest one. It is the first page of a long chat.
  Future<List<ChatMessage>> getNewestMessages(
    String chatId, {
    required int limit,
  }) async {
    final List<Map<String, dynamic>> maps = await _db.rawQuery(
      '''SELECT * FROM messages
         WHERE chat_id = ?
         ORDER BY timestamp DESC, message_id DESC
         LIMIT ?;''',
      [chatId, limit],
    );

    return _oldestFirst(maps);
  }

  /// The messages of a chat that are older than the given one.
  ///
  /// The message is identified by its time and its id, so a page never
  /// repeats a message and never skips one, even when two messages carry
  /// the same time.
  Future<List<ChatMessage>> getMessagesBefore(
    String chatId, {
    required int beforeTimestamp,
    required String beforeId,
    int? limit,
  }) async {
    final List<Map<String, dynamic>> maps = await _db.rawQuery(
      '''SELECT * FROM messages
         WHERE chat_id = ?
           AND (timestamp < ? OR (timestamp = ? AND message_id < ?))
         ORDER BY timestamp DESC, message_id DESC
         ${limit == null ? '' : 'LIMIT ?;'};''',
      [
        chatId,
        beforeTimestamp,
        beforeTimestamp,
        beforeId,
        if (limit != null) limit,
      ],
    );

    return _oldestFirst(maps);
  }

  /// Turns the rows of a query that reads the newest message first into a
  /// list that reads from the oldest message.
  List<ChatMessage> _oldestFirst(List<Map<String, dynamic>> maps) {
    return maps.reversed.map((map) => ChatMessage.fromDatabase(map)).toList();
  }

  Future<void> deleteMessages(List<ChatMessage> messages) async {
    await _db.transaction((txn) async {
      for (final message in messages) {
        await txn.delete(
          'messages',
          where: 'message_id = ?',
          whereArgs: [message.id],
        );
      }
    });

    unawaited(_cleanupDeletedImages());
  }

  // ? Should we trigger this cleanup on every message deletion?
  // ? Or should we run it on every app start?
  Future<void> _cleanupDeletedImages() async {
    try {
      final List<Map<String, dynamic>> results = await _db.query(
        'cleanup_jobs',
        columns: ['id', 'image_paths'],
        where: 'image_paths IS NOT NULL',
      );

      for (final result in results) {
        final images = StoredImages.resolve(result['image_paths']);

        if (images == null) {
          // The payload is unusable, so the job is dropped instead of being
          // retried forever; otherwise the queue grows without bound.
          await _deleteCleanupJob(result['id']);
          continue;
        }

        try {
          for (final image in images) {
            if (await image.exists()) {
              await image.delete();
            }
          }

          await _deleteCleanupJob(result['id']);
        } catch (_) {
          // The job stays queued so that the deletion is retried later.
        }
      }
    } catch (_) {
      // A failing cleanup must not surface as an unhandled error.
    }
  }

  Future<void> _deleteCleanupJob(Object? id) async {
    await _db.delete('cleanup_jobs', where: 'id = ?', whereArgs: [id]);
  }
}
