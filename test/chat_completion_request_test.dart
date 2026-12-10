import 'package:flutter_test/flutter_test.dart';
import 'package:reins/Models/api/chat_completion_request.dart';
import 'package:reins/Models/chat.dart';
import 'package:reins/Models/chat_message.dart';

void main() {
  test('fromChat sends the model and the messages', () async {
    final chat = Chat(
      model: 'gpt-4o-mini',
      title: 'New Chat',
    );

    final request = await ChatCompletionRequest.fromChat(
      chat,
      messages: [
        ChatMessage('Hello!', role: ChatMessageRole.user),
        ChatMessage('How can I help you?', role: ChatMessageRole.assistant),
      ],
    );

    final json = request.toJson();

    expect(json['model'], 'gpt-4o-mini');
    expect(json['messages'], hasLength(2));
    expect(json['messages'][0]['role'], 'user');
    expect(json['messages'][0]['content'], 'Hello!');
    expect(json['messages'][1]['role'], 'assistant');
    expect(json['messages'][1]['content'], 'How can I help you?');
    expect(json['stream'], false);
  });

  test('the system prompt is prepended as a system message', () async {
    final chat = Chat(
      model: 'gpt-4o-mini',
      systemPrompt: 'You are Mario from super mario bros, acting as an assistant.',
      title: 'New Chat',
    );

    final request = await ChatCompletionRequest.fromChat(
      chat,
      messages: [ChatMessage('Hello!', role: ChatMessageRole.user)],
    );

    final json = request.toJson();

    expect(json['messages'], hasLength(2));
    expect(json['messages'][0]['role'], 'system');
    expect(json['messages'][0]['content'], 'You are Mario from super mario bros, acting as an assistant.');
    expect(json['messages'][1]['role'], 'user');
  });

  test('a chat without a system prompt sends no system message', () async {
    final chat = Chat(model: 'gpt-4o-mini', title: 'New Chat');

    final request = await ChatCompletionRequest.fromChat(
      chat,
      messages: [ChatMessage('Hello!', role: ChatMessageRole.user)],
    );

    final json = request.toJson();

    expect(json['messages'], hasLength(1));
    expect(json['messages'][0]['role'], 'user');
  });

  test('the default options are sent as sampling parameters', () async {
    final chat = Chat(model: 'gpt-4o-mini', title: 'New Chat');

    final request = await ChatCompletionRequest.fromChat(chat, messages: const []);

    final json = request.toJson();

    expect(json['temperature'], 0.8);
    expect(json['top_p'], 0.9);
  });

  test('seed and max tokens are opt-in', () async {
    final chat = Chat(
      model: 'gpt-4o-mini',
      title: 'New Chat',
      options: ChatOptions(temperature: 0.5, seed: 42, maxTokens: 100, topP: 0.6),
    );

    final request = await ChatCompletionRequest.fromChat(chat, messages: const []);

    final json = request.toJson();

    expect(json['temperature'], 0.5);
    expect(json['top_p'], 0.6);
    expect(json['seed'], 42);
    expect(json['max_tokens'], 100);
  });

  test('unset seed and max tokens are not sent', () async {
    final chat = Chat(model: 'gpt-4o-mini', title: 'New Chat');

    final request = await ChatCompletionRequest.fromChat(chat, messages: const []);

    final json = request.toJson();

    expect(json.containsKey('seed'), isFalse);
    expect(json.containsKey('max_tokens'), isFalse);
  });

  test('a streaming request sets the stream flag', () async {
    final chat = Chat(model: 'gpt-4o-mini', title: 'New Chat');

    final request = await ChatCompletionRequest.fromChat(
      chat,
      messages: const [],
      stream: true,
    );

    expect(request.toJson()['stream'], true);
  });
}
