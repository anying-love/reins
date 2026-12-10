import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:reins/Utils/stored_images.dart';
import 'package:uuid/uuid.dart';

class ChatMessage {
  /// The unique identifier of the message.
  ///
  /// Generated lazily: streamed chunks create one message per token and
  /// most of them are never persisted, so the UUID is only materialized
  /// when the identifier is actually read.
  String? _id;
  String get id => _id ??= Uuid().v4();

  /// The text content of the message.
  String content;

  /// The image content of the message.
  List<File>? images;

  /// The date and time the message was created.
  DateTime createdAt;

  /// The role of the message.
  ChatMessageRole role;

  /// The reasoning ("thinking") delta of this message.
  ///
  /// Servers that expose reasoning send it in a dedicated field
  /// (`reasoning_content` or `reasoning`) instead of inlining `<think>`
  /// tags into [content].
  final String? thinking;

  ChatMessage(
    this.content, {
    String? id,
    required this.role,
    this.images,
    DateTime? createdAt,
    this.thinking,
  })  : _id = id,
        createdAt = createdAt ?? DateTime.now();

  /// Parses a non-streaming `chat/completions` response.
  factory ChatMessage.fromCompletion(Map<String, dynamic> json) {
    final choice = _firstChoice(json);
    final message = _asMap(choice['message']);

    final created = json['created'];

    return ChatMessage(
      _contentOf(message),
      role: ChatMessageRole.parse(message['role'] as String?),
      thinking: _readReasoning(message),
      createdAt: created is int
          ? DateTime.fromMillisecondsSinceEpoch(created * 1000)
          : DateTime.now(),
    );
  }

  /// Parses a single streamed `chat/completions` chunk.
  ///
  /// Both the content and the reasoning fields carry the delta only.
  factory ChatMessage.fromDelta(Map<String, dynamic> json) {
    final choice = _firstChoice(json);
    final delta = _asMap(choice['delta']);

    return ChatMessage(
      _contentOf(delta),
      role: ChatMessageRole.parse(delta['role'] as String?),
      thinking: _readReasoning(delta),
    );
  }

  factory ChatMessage.fromDatabase(Map<String, dynamic> map) {
    return ChatMessage(
      map['content'],
      id: map['message_id'],
      role: ChatMessageRole.fromString(map['role']),
      images: StoredImages.resolve(map['images']),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
    );
  }

  /// Composes the displayable content from the accumulated reasoning and answer.
  ///
  /// The reasoning is wrapped in a `<think>` block, which the markdown
  /// renderer (`ThinkBlockSyntax`) turns into a collapsible thought block.
  static String composeContent(String thinking, String content) {
    if (thinking.isEmpty) return content;
    return '<think>\n$thinking\n</think>\n$content';
  }

  /// The request body of this message.
  ///
  /// Attachments switch the content to the multimodal array form used by
  /// OpenAI-compatible vision endpoints.
  Future<Map<String, dynamic>> toApiJson() async {
    final attachments = images;
    if (attachments == null || attachments.isEmpty) {
      return {
        'role': role.name,
        'content': content,
      };
    }

    final parts = <Map<String, dynamic>>[
      {'type': 'text', 'text': content},
    ];

    var attached = 0;

    for (final image in attachments) {
      // An attachment that cannot be read is skipped instead of failing the
      // whole request; the message is still sent as plain text.
      if (!await image.exists()) continue;

      parts.add({
        'type': 'image_url',
        'image_url': {'url': await _toDataUrl(image)},
      });

      attached++;
    }

    if (attached == 0) {
      return {
        'role': role.name,
        'content': content,
      };
    }

    return {
      'role': role.name,
      'content': parts,
    };
  }

  Map<String, dynamic> toDatabaseMap() => {
        'message_id': id,
        'content': content,
        'images': StoredImages.store(images),
        'role': role.name,
        'timestamp': createdAt.millisecondsSinceEpoch,
      };

  static Map<String, dynamic> _firstChoice(Map<String, dynamic> json) {
    final choices = json['choices'];
    if (choices is List && choices.isNotEmpty) {
      return _asMap(choices.first);
    }
    return const {};
  }

  static Map<String, dynamic> _asMap(Object? value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return const {};
  }

  /// Reads the textual content of a message or a delta.
  ///
  /// The canonical form is a plain string. Some servers answer with the
  /// multimodal array form even when no image was requested; the text parts
  /// are concatenated in that case.
  static String _contentOf(Map<String, dynamic> source) {
    final value = source['content'];

    if (value is String) return value;

    if (value is List) {
      return value
          .whereType<Map>()
          .map((part) => part['text'])
          .whereType<String>()
          .join();
    }

    return '';
  }

  /// Reads the reasoning field across the naming variants in the wild.
  static String? _readReasoning(Map<String, dynamic> source) {
    final value = source['reasoning_content'] ?? source['reasoning'];
    if (value is String && value.isNotEmpty) {
      return value;
    }
    return null;
  }

  static Future<String> _toDataUrl(File file) async {
    final bytes = await file.readAsBytes();
    return 'data:${_mimeType(file)};base64,${base64Encode(bytes)}';
  }

  static String _mimeType(File file) {
    switch (path.extension(file.path).toLowerCase()) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.gif':
        return 'image/gif';
      case '.webp':
        return 'image/webp';
      case '.bmp':
        return 'image/bmp';
      default:
        return 'image/jpeg';
    }
  }
}

enum ChatMessageRole {
  user,
  assistant,
  system;

  factory ChatMessageRole.fromString(String role) {
    switch (role) {
      case 'user':
        return ChatMessageRole.user;
      case 'assistant':
        return ChatMessageRole.assistant;
      case 'system':
        return ChatMessageRole.system;
      default:
        throw ArgumentError('Unknown role: $role');
    }
  }

  /// Parses a role coming from an untrusted server response.
  ///
  /// Unknown roles fall back to [assistant] instead of throwing.
  static ChatMessageRole parse(String? role) {
    switch (role) {
      case 'user':
        return ChatMessageRole.user;
      case 'system':
        return ChatMessageRole.system;
      default:
        return ChatMessageRole.assistant;
    }
  }
}
