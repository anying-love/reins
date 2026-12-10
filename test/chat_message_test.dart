import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:reins/Models/chat_message.dart';

import 'test_fixtures.dart';

void main() {
  group('ChatMessage.fromCompletion', () {
    test('parses the assistant answer', () {
      final message = ChatMessage.fromCompletion({
        'choices': [
          {
            'message': {
              'role': 'assistant',
              'content': 'The answer is 42.',
            },
          },
        ],
      });

      expect(message.content, 'The answer is 42.');
      expect(message.role, ChatMessageRole.assistant);
      expect(message.thinking, isNull);
    });

    test('parses the reasoning field', () {
      final message = ChatMessage.fromCompletion({
        'choices': [
          {
            'message': {
              'role': 'assistant',
              'content': 'The answer is 42.',
              'reasoning_content': 'The user asks a factual question.',
            },
          },
        ],
      });

      expect(message.content, 'The answer is 42.');
      expect(message.thinking, 'The user asks a factual question.');
    });

    test('parses the alternative reasoning field', () {
      final message = ChatMessage.fromCompletion({
        'choices': [
          {
            'message': {
              'role': 'assistant',
              'content': 'The answer is 42.',
              'reasoning': 'Let me think it through.',
            },
          },
        ],
      });

      expect(message.thinking, 'Let me think it through.');
    });

    test('an empty response yields an empty message', () {
      final message = ChatMessage.fromCompletion(const {});

      expect(message.content, '');
      expect(message.role, ChatMessageRole.assistant);
      expect(message.thinking, isNull);
    });

    test('an unknown role falls back to assistant', () {
      final message = ChatMessage.fromCompletion({
        'choices': [
          {
            'message': {
              'role': 'wizard',
              'content': 'Hello.',
            },
          },
        ],
      });

      expect(message.role, ChatMessageRole.assistant);
    });
  });

  group('ChatMessage.fromDelta', () {
    test('parses the streamed delta', () {
      final message = ChatMessage.fromDelta({
        'choices': [
          {
            'delta': {
              'role': 'assistant',
              'content': 'Partial',
            },
          },
        ],
      });

      expect(message.content, 'Partial');
      expect(message.role, ChatMessageRole.assistant);
    });

    test('parses a streamed reasoning delta', () {
      final message = ChatMessage.fromDelta({
        'choices': [
          {
            'delta': {
              'content': '',
              'reasoning_content': 'Thinking...',
            },
          },
        ],
      });

      expect(message.content, '');
      expect(message.thinking, 'Thinking...');
    });
  });

  group('ChatMessage.toApiJson', () {
    test('sends a plain text message', () async {
      final json = await ChatMessage('Hello!', role: ChatMessageRole.user).toApiJson();

      expect(json['role'], 'user');
      expect(json['content'], 'Hello!');
    });

    test('sends the multimodal array when attachments are present', () async {
      final image = ensureImageFixture(name: 'chat_message_image.png');

      final json = await ChatMessage(
        'Look at this',
        role: ChatMessageRole.user,
        images: [image],
      ).toApiJson();

      expect(json['role'], 'user');
      expect(json['content'], isA<List>());

      final parts = json['content'] as List;
      expect(parts.first, {'type': 'text', 'text': 'Look at this'});
      expect(parts[1]['type'], 'image_url');
      expect(
        (parts[1]['image_url'] as Map)['url'],
        startsWith('data:image/png;base64,'),
      );
    });
  });

  group('ChatMessage.composeContent', () {
    test('wraps the reasoning into a think block', () {
      expect(
        ChatMessage.composeContent('because of reasons', 'the answer'),
        '<think>\nbecause of reasons\n</think>\nthe answer',
      );
    });

    test('returns the content untouched when there is no reasoning', () {
      expect(ChatMessage.composeContent('', 'the answer'), 'the answer');
    });
  });

  group('multimodal content', () {
    test('an array content is read as text', () {
      final message = ChatMessage.fromCompletion({
        'choices': [
          {
            'message': {
              'role': 'assistant',
              'content': [
                {'type': 'text', 'text': 'Hello '},
                {'type': 'text', 'text': 'world'},
              ],
            }
          }
        ]
      });

      expect(message.content, 'Hello world');
    });

    test('an array delta is read as text', () {
      final message = ChatMessage.fromDelta({
        'choices': [
          {
            'delta': {
              'role': 'assistant',
              'content': [
                {'type': 'text', 'text': 'chunk'},
              ],
            }
          }
        ]
      });

      expect(message.content, 'chunk');
    });

    test('an unreadable attachment falls back to plain text', () async {
      final missing = File(path.join(Directory.current.path, 'test', 'assets', 'missing_image.png'));

      final json = await ChatMessage(
        'Look at this',
        role: ChatMessageRole.user,
        images: [missing],
      ).toApiJson();

      expect(json['role'], 'user');
      expect(json['content'], 'Look at this');
    });
  });
}
