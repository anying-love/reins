import 'dart:convert';

import 'package:uuid/uuid.dart';

/// A chat session bound to a specific model.
class Chat {
  final String id;
  final String model;
  final String title;
  final String? systemPrompt;
  final ChatOptions options;

  Chat({
    String? id,
    required this.model,
    String? title,
    this.systemPrompt,
    ChatOptions? options,
  })  : id = id ?? Uuid().v4(),
        title = title ?? 'New Chat',
        options = options ?? ChatOptions();

  factory Chat.fromMap(Map<String, dynamic> map) {
    return Chat(
      id: map['chat_id'],
      model: map['model'],
      title: map['chat_title'],
      systemPrompt: map['system_prompt'],
      options: map['options'] != null ? ChatOptions.fromJson(map['options']) : null,
    );
  }
}

/// Sampling options forwarded to an OpenAI-compatible endpoint.
///
/// Only parameters that every OpenAI-compatible server accepts are kept.
/// Dialect-specific knobs have no equivalent here and are never sent,
/// because strict servers reject unknown fields with `400`.
class ChatOptions {
  /// Controls the randomness of the output. Higher values are more creative.
  double temperature;

  /// Fixes the random seed. `0` means "not set" and is not sent.
  int seed;

  /// Upper bound on the generated tokens. `-1` means "not set" and is not sent.
  int maxTokens;

  /// Nucleus sampling cutoff.
  double topP;

  ChatOptions({
    double? temperature,
    int? seed,
    int? maxTokens,
    double? topP,
  })  : temperature = temperature ?? 0.8,
        seed = seed ?? 0,
        maxTokens = maxTokens ?? -1,
        topP = topP ?? 0.9;

  factory ChatOptions.fromMap(Map<String, dynamic> map) {
    return ChatOptions(
      temperature: (map['temperature'] as num?)?.toDouble(),
      seed: (map['seed'] as num?)?.toInt(),
      maxTokens: (map['max_tokens'] as num?)?.toInt(),
      topP: (map['top_p'] as num?)?.toDouble(),
    );
  }

  factory ChatOptions.fromJson(String json) {
    try {
      final decoded = jsonDecode(json);
      if (decoded is Map) {
        return ChatOptions.fromMap(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // A corrupted row must not prevent the chat from being loaded.
    }

    return ChatOptions();
  }

  /// The request parameters sent to the endpoint.
  ///
  /// `seed` and `max_tokens` are opt-in: several OpenAI-compatible servers
  /// reject them outright, so they are only sent once explicitly configured.
  Map<String, dynamic> toApiParameters() {
    return {
      'temperature': temperature,
      'top_p': topP,
      if (maxTokens > 0) 'max_tokens': maxTokens,
      if (seed != 0) 'seed': seed,
    };
  }

  /// The persisted representation.
  Map<String, dynamic> toMap() {
    return {
      'temperature': temperature,
      'seed': seed,
      'max_tokens': maxTokens,
      'top_p': topP,
    };
  }

  String toJson() {
    return jsonEncode(toMap());
  }
}
