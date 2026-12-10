import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:reins/Models/api_config.dart';
import 'package:reins/Models/api_exception.dart';
import 'package:reins/Models/chat.dart';
import 'package:reins/Models/chat_message.dart';
import 'package:reins/Services/openai_service.dart';

/// End-to-end tests of the transport against a real HTTP server.
///
/// The mocked suite in `openai_service_test.dart` verifies the parsing rules;
/// this suite verifies the actual wire format: the request line, the headers
/// and the body that reach the server.
void main() {
  late HttpServer server;
  late String baseUrl;

  /// The requests the server received.
  late List<HttpRequest> received;

  /// The bodies the server received, in the same order as [received].
  late List<String> bodies;

  setUp(() async {
    received = [];
    bodies = [];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    baseUrl = 'http://${server.address.address}:${server.port}/v1';
  });

  tearDown(() async {
    await server.close(force: true);
  });

  /// Reads the body of a request into [bodies].
  Future<void> capture(HttpRequest request) async {
    bodies.add(await utf8.decodeStream(request));
  }

  test('the model list is requested over a real connection', () async {
    server.listen((request) async {
      received.add(request);
      await capture(request);

      request.response.headers.contentType = ContentType.json;
      request.response.write(
        json.encode({
          'object': 'list',
          'data': [
            {'id': 'live-model-a'},
            {'id': 'live-model-b'},
          ],
        }),
      );
      await request.response.close();
    });

    final service = OpenAiService(
      config: ApiConfig(baseUrl: baseUrl, apiKey: 'sk-live-key'),
    );

    final models = await service.listModels();

    expect(models.map((m) => m.id), ['live-model-a', 'live-model-b']);
    expect(received.single.method, 'GET');
    expect(received.single.uri.path, '/v1/models');
    expect(received.single.headers.value('authorization'), 'Bearer sk-live-key');
  });

  test('the chat request carries the openai message shape', () async {
    server.listen((request) async {
      received.add(request);
      await capture(request);

      request.response.headers.contentType = ContentType.json;
      request.response.write(
        json.encode({
          'choices': [
            {
              'message': {
                'role': 'assistant',
                'content': 'Hi from the server',
              },
            },
          ],
        }),
      );
      await request.response.close();
    });

    final service = OpenAiService(
      config: ApiConfig(baseUrl: baseUrl, apiKey: 'sk-live-key'),
    );

    final chunks = await service
        .chatStream(
          [ChatMessage('Hello', role: ChatMessageRole.user)],
          chat: Chat(model: 'live-model-a', systemPrompt: 'Be brief.'),
        )
        .toList();

    expect(chunks.single.content, 'Hi from the server');

    final request = received.single;
    expect(request.method, 'POST');
    expect(request.uri.path, '/v1/chat/completions');
    expect(request.headers.value('authorization'), 'Bearer sk-live-key');

    final body = json.decode(bodies.single) as Map<String, dynamic>;
    expect(body['model'], 'live-model-a');
    expect(body['stream'], true);
    expect(body['messages'], hasLength(2));
    expect((body['messages'] as List).first, {
      'role': 'system',
      'content': 'Be brief.',
    });
  });

  test('the streamed response is parsed over a real socket', () async {
    server.listen((request) async {
      received.add(request);
      await capture(request);

      request.response.headers.set(HttpHeaders.contentTypeHeader, 'text/event-stream');

      request.response.write('data: {"choices":[{"delta":{"content":"Hello"}}]}\n\n');
      await request.response.flush();

      request.response.write('data: {"choices":[{"delta":{"content":" world"}}]}\n\n');
      await request.response.flush();

      request.response.write('data: [DONE]\n\n');
      await request.response.close();
    });

    final service = OpenAiService(
      config: ApiConfig(baseUrl: baseUrl, apiKey: 'sk-live-key'),
    );

    final chunks = await service
        .chatStream(
          [ChatMessage('Hello', role: ChatMessageRole.user)],
          chat: Chat(model: 'live-model-a'),
        )
        .toList();

    expect(chunks.map((c) => c.content).join(), 'Hello world');

    final body = json.decode(bodies.single) as Map<String, dynamic>;
    expect(body['stream'], true);
  });

  test('the done marker ends a connection the server keeps open', () async {
    server.listen((request) async {
      await capture(request);

      // Without this the test server holds the body back until the response
      // is closed, and the client would see nothing at all.
      request.response.bufferOutput = false;
      request.response.headers.set(HttpHeaders.contentTypeHeader, 'text/event-stream');
      request.response.write('data: {"choices":[{"delta":{"content":"Hello"}}]}\n\n');
      request.response.write('data: [DONE]\n\n');
      await request.response.flush();

      // The connection is deliberately left open: a client that waits for the
      // socket to close would stall until the timeout.
    });

    final service = OpenAiService(
      config: ApiConfig(
        baseUrl: baseUrl,
        apiKey: 'sk-live-key',
        timeout: const Duration(seconds: 2),
      ),
    );

    final stopwatch = Stopwatch()..start();

    final chunks = await service
        .chatStream(
          [ChatMessage('Hello', role: ChatMessageRole.user)],
          chat: Chat(model: 'live-model-a'),
        )
        .toList();

    stopwatch.stop();

    expect(chunks.map((c) => c.content).join(), 'Hello');
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 2)));
  });

  test('a real 401 is reported without leaking the key', () async {
    server.listen((request) async {
      received.add(request);
      await capture(request);

      request.response.statusCode = 401;
      request.response.write('{"error":{"message":"invalid api key"}}');
      await request.response.close();
    });

    final service = OpenAiService(
      config: ApiConfig(baseUrl: baseUrl, apiKey: 'sk-live-key'),
    );

    await expectLater(
      service.listModels(),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 401)
            .having((e) => e.toString(), 'toString', isNot(contains('sk-live-key'))),
      ),
    );
  });

  test('the reason of a refused request reaches the user', () async {
    server.listen((request) async {
      await capture(request);

      request.response.statusCode = 400;
      request.response.write('{"error":{"message":"model not found"}}');
      await request.response.close();
    });

    final service = OpenAiService(
      config: ApiConfig(baseUrl: baseUrl, apiKey: 'sk-live-key'),
    );

    await expectLater(
      service
          .chatStream(
            [ChatMessage('Hello', role: ChatMessageRole.user)],
            chat: Chat(model: 'live-model-a'),
          )
          .toList(),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 400)
            .having((e) => e.serverMessage, 'serverMessage', 'model not found'),
      ),
    );
  });

  test('a server that refuses the sampling parameters gets a bare retry', () async {
    server.listen((request) async {
      await capture(request);

      final body = json.decode(bodies.last) as Map<String, dynamic>;

      if (body.containsKey('temperature') || body.containsKey('top_p')) {
        request.response.statusCode = 400;
        request.response.write('{"error":{"message":"unsupported parameter"}}');
        await request.response.close();
        return;
      }

      request.response.headers.set(HttpHeaders.contentTypeHeader, 'text/event-stream');
      request.response.write('data: {"choices":[{"delta":{"content":"Hi"}}]}\n\n');
      await request.response.close();
    });

    final service = OpenAiService(
      config: ApiConfig(baseUrl: baseUrl, apiKey: 'sk-live-key'),
    );

    final chunks = await service
        .chatStream(
          [ChatMessage('Hello', role: ChatMessageRole.user)],
          chat: Chat(model: 'live-model-a'),
        )
        .toList();

    expect(chunks.map((c) => c.content).join(), 'Hi');
    expect(bodies, hasLength(2));
  });

  test('a refused request reports its reason over the stream as well', () async {
    server.listen((request) async {
      await capture(request);

      request.response.statusCode = 400;
      request.response.write('{"error":{"message":"unsupported parameter"}}');
      await request.response.close();
    });

    final service = OpenAiService(
      config: ApiConfig(baseUrl: baseUrl, apiKey: 'sk-live-key'),
    );

    await expectLater(
      service
          .chatStream(
            [ChatMessage('Hello', role: ChatMessageRole.user)],
            chat: Chat(model: 'live-model-a'),
          )
          .toList(),
      throwsA(
        isA<ApiException>().having((e) => e.serverMessage, 'serverMessage', 'unsupported parameter'),
      ),
    );
  });

  test('a server that echoes the key does not put it on the screen', () async {
    server.listen((request) async {
      await capture(request);

      request.response.statusCode = 401;
      request.response.write('{"error":{"message":"invalid key sk-live-key"}}');
      await request.response.close();
    });

    final service = OpenAiService(
      config: ApiConfig(baseUrl: baseUrl, apiKey: 'sk-live-key'),
    );

    await expectLater(
      service.listModels(),
      throwsA(
        isA<ApiException>()
            .having((e) => e.serverMessage, 'serverMessage', contains('***'))
            .having((e) => e.serverMessage, 'serverMessage', isNot(contains('sk-live-key')))
            .having((e) => e.toString(), 'toString', isNot(contains('sk-live-key'))),
      ),
    );
  });

  test('a body that is not an error object is never shown', () async {
    server.listen((request) async {
      await capture(request);

      request.response.statusCode = 400;
      request.response.write('<html>Bad Request</html>');
      await request.response.close();
    });

    final service = OpenAiService(
      config: ApiConfig(baseUrl: baseUrl, apiKey: 'sk-live-key'),
    );

    await expectLater(
      service.listModels(),
      throwsA(isA<ApiException>().having((e) => e.serverMessage, 'serverMessage', isNull)),
    );
  });

  test('a real 404 on the models endpoint offers the manual fallback', () async {
    server.listen((request) async {
      received.add(request);
      await capture(request);

      request.response.statusCode = 404;
      await request.response.close();
    });

    final service = OpenAiService(
      config: ApiConfig(baseUrl: baseUrl, apiKey: 'sk-live-key'),
    );

    await expectLater(
      service.listModels(),
      throwsA(
        isA<ApiException>().having((e) => e.errorKey, 'errorKey', ApiErrorKey.modelsUnsupported),
      ),
    );
  });

  test('an unreachable endpoint is reported as a network error', () async {
    // Close the server so nothing answers on the port any more.
    await server.close(force: true);

    final service = OpenAiService(
      config: ApiConfig(
        baseUrl: baseUrl,
        apiKey: 'sk-live-key',
        timeout: const Duration(seconds: 5),
      ),
    );

    await expectLater(
      service.listModels(),
      throwsA(isA<ApiException>().having((e) => e.errorKey, 'errorKey', ApiErrorKey.network)),
    );
  });

  test('a redirect to another origin does not carry the key', () async {
    // A second origin on the same host: the port makes it a different origin.
    final other = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

    String? receivedAuthorization;

    other.listen((request) async {
      receivedAuthorization = request.headers.value('authorization');

      request.response.headers.contentType = ContentType.json;
      request.response.write(json.encode({'object': 'list', 'data': []}));
      await request.response.close();
    });

    server.listen((request) async {
      await capture(request);

      request.response.statusCode = 302;
      request.response.headers.set(
        HttpHeaders.locationHeader,
        'http://${other.address.address}:${other.port}/v1/models',
      );
      await request.response.close();
    });

    try {
      final service = OpenAiService(
        config: ApiConfig(baseUrl: baseUrl, apiKey: 'sk-live-key'),
      );

      await service.listModels();

      // The key belongs to the endpoint the user configured, so it must not
      // follow a redirect to somewhere else.
      expect(receivedAuthorization, isNull);
    } finally {
      await other.close(force: true);
    }
  });
}
