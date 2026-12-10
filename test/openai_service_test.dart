import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:reins/Models/api_config.dart';
import 'package:reins/Models/api_exception.dart';
import 'package:reins/Models/chat.dart';
import 'package:reins/Models/chat_message.dart';
import 'package:reins/Services/openai_service.dart';

const String _baseUrl = 'https://api.example.com/v1';
const String _apiKey = 'sk-super-secret-key';

OpenAiService _service(
  http.Client client, {
  String baseUrl = _baseUrl,
  String apiKey = _apiKey,
  Duration timeout = const Duration(seconds: 10),
}) {
  return OpenAiService(
    config: ApiConfig(baseUrl: baseUrl, apiKey: apiKey, timeout: timeout),
    client: client,
  );
}

Chat _chat({String model = 'gpt-4o-mini'}) {
  return Chat(
    model: model,
    title: 'Test chat',
    systemPrompt: 'You are a helpful assistant.',
  );
}

/// A streaming handler that replies with the given event-stream body.
http.Client _streamingClient(String body, {List<String>? chunks}) {
  return MockClient.streaming((request, _) async {
    final parts = chunks ?? <String>[body];
    return http.StreamedResponse(
      Stream.fromIterable(parts.map((part) => utf8.encode(part))),
      200,
      headers: const {'content-type': 'text/event-stream'},
      request: request,
    );
  });
}

void main() {
  group('listModels', () {
    test('requests the models endpoint with a bearer token', () async {
      late Uri requestedUri;
      late Map<String, String> requestedHeaders;

      final client = MockClient((request) async {
        requestedUri = request.url;
        requestedHeaders = request.headers;
        return http.Response(json.encode({'data': []}), 200);
      });

      await _service(client).listModels();

      expect(requestedUri.toString(), 'https://api.example.com/v1/models');
      expect(requestedHeaders['Authorization'], 'Bearer $_apiKey');
    });

    test('the api key never appears in the url', () async {
      late Uri requestedUri;

      final client = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(json.encode({'data': []}), 200);
      });

      await _service(client).listModels();

      expect(requestedUri.query, isEmpty);
      expect(requestedUri.toString(), isNot(contains(_apiKey)));
    });

    test('reads the ids from a data array', () async {
      final client = MockClient((_) async {
        return http.Response(
          json.encode({
            'object': 'list',
            'data': [
              {'id': 'gpt-4o-mini', 'owned_by': 'openai'},
              {'id': 'gpt-4o', 'owned_by': 'openai'},
            ],
          }),
          200,
        );
      });

      final models = await _service(client).listModels();

      expect(models.map((m) => m.id), ['gpt-4o-mini', 'gpt-4o']);
    });

    test('reads the ids from the models and result variants', () async {
      final modelsClient = MockClient((_) async {
        return http.Response(
          json.encode({
            'models': [
              {'id': 'from-models'},
            ],
          }),
          200,
        );
      });
      final resultClient = MockClient((_) async {
        return http.Response(
          json.encode({
            'result': [
              {'id': 'from-result'},
            ],
          }),
          200,
        );
      });

      expect((await _service(modelsClient).listModels()).map((m) => m.id), [
        'from-models',
      ]);
      expect((await _service(resultClient).listModels()).map((m) => m.id), [
        'from-result',
      ]);
    });

    test('reads a bare top-level array', () async {
      final client = MockClient((_) async {
        return http.Response(
          json.encode([
            {'id': 'variant-model'},
          ]),
          200,
        );
      });

      final models = await _service(client).listModels();

      expect(models.map((m) => m.id), ['variant-model']);
    });

    test('accepts name as a fallback for id', () async {
      final client = MockClient((_) async {
        return http.Response(
          json.encode({
            'data': [
              {'name': 'named-model'},
            ],
          }),
          200,
        );
      });

      final models = await _service(client).listModels();

      expect(models.map((m) => m.id), ['named-model']);
    });

    test('an empty list is not an error', () async {
      final client = MockClient((_) async {
        return http.Response(json.encode({'data': []}), 200);
      });

      expect(await _service(client).listModels(), isEmpty);
    });

    test('a payload that is not an object yields no models', () async {
      final client = MockClient((_) async {
        return http.Response(json.encode('just a string'), 200);
      });

      expect(await _service(client).listModels(), isEmpty);
    });

    test(
      'a 404 marks the endpoint as not supporting model discovery',
      () async {
        final client = MockClient((_) async {
          return http.Response('not found', 404);
        });

        await expectLater(
          _service(client).listModels(),
          throwsA(
            isA<ApiException>()
                .having((e) => e.errorKey, 'errorKey', ApiErrorKey.modelsUnsupported)
                .having((e) => e.statusCode, 'statusCode', 404),
          ),
        );
      },
    );

    test(
      'a 405 marks the endpoint as not supporting model discovery',
      () async {
        final client = MockClient((_) async {
          return http.Response('method not allowed', 405);
        });

        await expectLater(
          _service(client).listModels(),
          throwsA(
            isA<ApiException>()
                .having((e) => e.errorKey, 'errorKey', ApiErrorKey.modelsUnsupported)
                .having((e) => e.statusCode, 'statusCode', 405),
          ),
        );
      },
    );
  });

  group('chatStream', () {
    test('posts to the chat completions endpoint', () async {
      late Uri requestedUri;
      late String requestedMethod;
      late Map<String, dynamic> requestedBody;

      final client = MockClient((request) async {
        requestedUri = request.url;
        requestedMethod = request.method;
        requestedBody = json.decode(request.body) as Map<String, dynamic>;
        return http.Response(
          json.encode({
            'choices': [
              {
                'message': {'role': 'assistant', 'content': 'Hi there'},
              },
            ],
          }),
          200,
        );
      });

      final chunks = await _service(client).chatStream([
        ChatMessage('Hello', role: ChatMessageRole.user),
      ], chat: _chat()).toList();

      expect(requestedMethod, 'POST');
      expect(
        requestedUri.toString(),
        'https://api.example.com/v1/chat/completions',
      );
      expect(requestedBody['model'], 'gpt-4o-mini');
      expect(requestedBody['stream'], true);
      expect(requestedBody['messages'], hasLength(2));
      expect(requestedBody['messages'][0]['role'], 'system');
      expect(requestedBody['messages'][1]['role'], 'user');
      expect(chunks.single.content, 'Hi there');
      expect(chunks.single.role, ChatMessageRole.assistant);
    });

    test('parses the server-sent events', () async {
      final client = _streamingClient(
        'data: {"choices":[{"delta":{"role":"assistant","content":"Hello"}}]}\n\n'
        'data: {"choices":[{"delta":{"content":" world"}}]}\n\n'
        'data: [DONE]\n\n',
      );

      final chunks = await _service(client).chatStream([
        ChatMessage('Hello', role: ChatMessageRole.user),
      ], chat: _chat()).toList();

      expect(chunks.map((c) => c.content).join(), 'Hello world');
      expect(chunks.first.role, ChatMessageRole.assistant);
    });

    test('reassembles events that are split across network chunks', () async {
      const full =
          'data: {"choices":[{"delta":{"content":"Hello"}}]}\n\ndata: [DONE]\n\n';
      final splitAt = full.indexOf('"content"') + 10;

      final client = _streamingClient(
        full,
        chunks: [full.substring(0, splitAt), full.substring(splitAt)],
      );

      final chunks = await _service(client).chatStream([
        ChatMessage('Hello', role: ChatMessageRole.user),
      ], chat: _chat()).toList();

      expect(chunks.map((c) => c.content).join(), 'Hello');
    });

    test('the done marker ends a connection the server keeps open', () async {
      final controller = StreamController<List<int>>();

      final client = MockClient.streaming((request, _) async {
        return http.StreamedResponse(
          controller.stream,
          200,
          headers: const {'content-type': 'text/event-stream'},
          request: request,
        );
      });

      final chunksFuture = _service(client, timeout: const Duration(seconds: 2))
          .chatStream([
            ChatMessage('Hello', role: ChatMessageRole.user),
          ], chat: _chat())
          .toList();

      controller.add(
        utf8.encode(
          'data: {"choices":[{"delta":{"content":"Hello"}}]}\n\ndata: [DONE]\n\n',
        ),
      );

      // Without honouring the marker the stream would wait for this
      // connection to close and only then end, with a timeout error.
      final chunks = await chunksFuture;

      expect(chunks.map((c) => c.content).join(), 'Hello');

      await controller.close();
    }, timeout: const Timeout(Duration(seconds: 10)));

    test('ignores malformed payloads without breaking the stream', () async {
      final client = _streamingClient(
        'event: message\n'
        'data: {not json}\n'
        'data: \n'
        'data: {"choices":[{"delta":{"content":"ok"}}]}\n'
        'data: [DONE]\n',
      );

      final chunks = await _service(client).chatStream([
        ChatMessage('Hello', role: ChatMessageRole.user),
      ], chat: _chat()).toList();

      expect(chunks.map((c) => c.content).join(), 'ok');
    });

    test(
      'falls back to a single json document when the server does not stream',
      () async {
        final client = MockClient.streaming((request, _) async {
          return http.StreamedResponse(
            Stream.value(
              utf8.encode(
                json.encode({
                  'choices': [
                    {
                      'message': {
                        'role': 'assistant',
                        'content': 'Not streamed',
                      },
                    },
                  ],
                }),
              ),
            ),
            200,
            headers: const {'content-type': 'application/json'},
            request: request,
          );
        });

        final chunks = await _service(client).chatStream([
          ChatMessage('Hello', role: ChatMessageRole.user),
        ], chat: _chat()).toList();

        expect(chunks.map((c) => c.content).join(), 'Not streamed');
      },
    );

    test('a json answer without choices is an invalid response', () async {
      final client = MockClient.streaming((request, _) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode(json.encode({'object': 'chat.completion'}))),
          200,
          headers: const {'content-type': 'application/json'},
          request: request,
        );
      });

      await expectLater(
        _service(client).chatStream([
          ChatMessage('Hello', role: ChatMessageRole.user),
        ], chat: _chat()).toList(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.errorKey,
            'errorKey',
            ApiErrorKey.invalidResponse,
          ),
        ),
      );
    });

    test('requests the stream flag', () async {
      late Map<String, dynamic> requestedBody;
      late String? acceptHeader;

      final client = MockClient.streaming((request, bodyStream) async {
        acceptHeader = request.headers['Accept'];
        requestedBody =
            json.decode(await bodyStream.bytesToString())
                as Map<String, dynamic>;
        return http.StreamedResponse(
          Stream.value(utf8.encode('data: [DONE]\n\n')),
          200,
          headers: const {'content-type': 'text/event-stream'},
          request: request,
        );
      });

      await _service(client).chatStream([
        ChatMessage('Hello', role: ChatMessageRole.user),
      ], chat: _chat()).toList();

      expect(requestedBody['stream'], true);
      expect(acceptHeader, 'text/event-stream');
    });
  });

  group('error handling', () {
    test('a 401 is reported without leaking the api key', () async {
      final client = MockClient((_) async {
        return http.Response('unauthorized', 401);
      });

      await expectLater(
        _service(client).listModels(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having(
                (e) => e.toString(),
                'toString',
                isNot(contains(_apiKey)),
              ),
        ),
      );
    });

    test('a 404 on the chat endpoint keeps its status code', () async {
      final client = MockClient((_) async {
        return http.Response('not found', 404);
      });

      await expectLater(
        _service(client).chatStream([
          ChatMessage('Hello', role: ChatMessageRole.user),
        ], chat: _chat()).toList(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 404)
              .having(
                (e) => e.toString(),
                'toString',
                isNot(contains(_apiKey)),
              ),
        ),
      );
    });

    test('a 429 is reported with its status code', () async {
      final client = MockClient((_) async {
        return http.Response('too many requests', 429);
      });

      await expectLater(
        _service(client).listModels(),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 429),
        ),
      );
    }, timeout: const Timeout(Duration(seconds: 20)));

    test('a 500 is retried and then reported', () async {
      var attempts = 0;
      final client = MockClient((_) async {
        attempts++;
        return http.Response('server error', 500);
      });

      await expectLater(
        _service(client).listModels(),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );

      expect(attempts, greaterThan(1));
    }, timeout: const Timeout(Duration(seconds: 20)));

    test('a timeout is reported with the timeout key', () async {
      final client = MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        return http.Response(json.encode({'data': []}), 200);
      });

      await expectLater(
        _service(
          client,
          timeout: const Duration(milliseconds: 50),
        ).listModels(),
        throwsA(
          isA<ApiException>().having((e) => e.errorKey, 'errorKey', ApiErrorKey.timeout),
        ),
      );
    }, timeout: const Timeout(Duration(seconds: 20)));

    test('an unreachable host is reported with the network key', () async {
      final client = MockClient((_) async {
        throw http.ClientException('Connection refused');
      });

      await expectLater(
        _service(client).listModels(),
        throwsA(
          isA<ApiException>().having((e) => e.errorKey, 'errorKey', ApiErrorKey.network),
        ),
      );
    }, timeout: const Timeout(Duration(seconds: 20)));

    test(
      'a malformed response is reported with the invalid response key',
      () async {
        final client = MockClient((_) async {
          return http.Response('this is not json', 200);
        });

        await expectLater(
          _service(client).listModels(),
          throwsA(
            isA<ApiException>().having(
              (e) => e.errorKey,
              'errorKey',
              ApiErrorKey.invalidResponse,
            ),
          ),
        );
      },
    );
  });

  group('successful status codes', () {
    test('a 201 model list is accepted', () async {
      final client = MockClient((_) async {
        return http.Response(
          json.encode({
            'data': [
              {'id': 'gpt-4o-mini'},
            ],
          }),
          201,
        );
      });

      final models = await _service(client).listModels();

      expect(models.map((model) => model.id), ['gpt-4o-mini']);
    });

    test('a 202 chat completion is accepted', () async {
      final client = MockClient((_) async {
        return http.Response(
          json.encode({
            'choices': [
              {
                'message': {'role': 'assistant', 'content': 'Hello'},
              },
            ],
          }),
          202,
        );
      });

      final chunks = await _service(client).chatStream([
        ChatMessage('Hi', role: ChatMessageRole.user),
      ], chat: _chat()).toList();

      expect(chunks.single.content, 'Hello');
    });

    test('a 206 streamed completion is accepted', () async {
      final client = MockClient.streaming((request, _) async {
        return http.StreamedResponse(
          Stream.fromIterable([
            utf8.encode(
              'data: {"choices":[{"delta":{"content":"Hi"}}]}\n\ndata: [DONE]\n\n',
            ),
          ]),
          206,
          headers: const {'content-type': 'text/event-stream'},
          request: request,
        );
      });

      final chunks = await _service(client).chatStream([
        ChatMessage('Hi', role: ChatMessageRole.user),
      ], chat: _chat()).toList();

      expect(chunks.map((chunk) => chunk.content).join(), 'Hi');
    });
  });

  group('streamed idle timeout', () {
    test(
      'a server that stops sending ends the stream with the timeout key',
      () async {
        final client = MockClient.streaming((request, _) async {
          // Kept open on purpose: the test simulates a stalled server.
          // ignore: close_sinks
          final controller = StreamController<List<int>>();

          // The connection stays open but no further data arrives.
          return http.StreamedResponse(
            controller.stream,
            200,
            headers: const {'content-type': 'text/event-stream'},
            request: request,
          );
        });

        await expectLater(
          _service(
            client,
            timeout: const Duration(milliseconds: 100),
          ).chatStream([
            ChatMessage('Hi', role: ChatMessageRole.user),
          ], chat: _chat()),
          emitsError(
            isA<ApiException>().having(
              (e) => e.errorKey,
              'errorKey',
              ApiErrorKey.timeout,
            ),
          ),
        );
      },
      timeout: const Timeout(Duration(seconds: 20)),
    );
  });
}
