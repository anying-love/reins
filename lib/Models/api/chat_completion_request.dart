import 'package:reins/Models/chat.dart';
import 'package:reins/Models/chat_message.dart';

/// Request body for `POST {baseUrl}/chat/completions`.
class ChatCompletionRequest {
  /// The model to run.
  final String model;

  /// The conversation, in the OpenAI `role`/`content` shape.
  final List<Map<String, dynamic>> messages;

  /// Sampling parameters forwarded to the endpoint.
  final Map<String, dynamic> parameters;

  /// Whether the endpoint should stream the response.
  final bool stream;

  ChatCompletionRequest({
    required this.model,
    required this.messages,
    this.parameters = const {},
    this.stream = false,
  });

  /// Builds a request from a chat and its message history.
  ///
  /// The chat's system prompt is prepended as a `system` message, which is
  /// how OpenAI-compatible endpoints expect instructions to be passed.
  static Future<ChatCompletionRequest> fromChat(
    Chat chat, {
    required List<ChatMessage> messages,
    bool stream = false,
  }) async {
    final payload = <Map<String, dynamic>>[];

    final systemPrompt = chat.systemPrompt;
    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      payload.add({'role': 'system', 'content': systemPrompt});
    }

    payload.addAll(await Future.wait(messages.map((m) => m.toApiJson())));

    return ChatCompletionRequest(
      model: chat.model,
      messages: payload,
      parameters: chat.options.toApiParameters(),
      stream: stream,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'model': model,
      'messages': messages,
      ...parameters,
      'stream': stream,
    };
  }

  /// The same request without the optional sampling parameters.
  ///
  /// `model`, `messages` and `stream` are the only fields the OpenAI schema
  /// requires, so this form is accepted by every OpenAI-compatible server.
  ChatCompletionRequest withoutParameters() {
    return ChatCompletionRequest(
      model: model,
      messages: messages,
      stream: stream,
    );
  }
}
