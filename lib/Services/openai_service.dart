import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:reins/Models/ai_model.dart';
import 'package:reins/Models/api/chat_completion_request.dart';
import 'package:reins/Models/api_config.dart';
import 'package:reins/Models/api_exception.dart';
import 'package:reins/Models/chat.dart';
import 'package:reins/Models/chat_message.dart';
import 'package:reins/Services/model_client.dart';
import 'package:reins/Utils/api_base_url.dart';

/// Client for OpenAI-compatible HTTP endpoints.
///
/// Speaks the OpenAI dialect: `GET {baseUrl}/models` and
/// `POST {baseUrl}/chat/completions`, authenticated with a bearer token.
/// The key is only ever sent in the `Authorization` header — never in the
/// URL and never included in an error message.
class OpenAiService implements ModelClient {
  /// How many times a transient failure is retried before giving up.
  static const int _maxAttempts = 3;

  ApiConfig _config;
  final http.Client _client;

  OpenAiService({
    required ApiConfig config,
    http.Client? client,
  })  : _config = config,
        _client = client ?? http.Client();

  /// The active connection settings.
  @override
  ApiConfig get config => _config;

  /// Releases the underlying HTTP client.
  ///
  /// The settings page creates a throwaway client for its connection test,
  /// so it has to be closed once the probe is done.
  void dispose() {
    _client.close();
  }

  /// Replaces the active settings, e.g. after the user saves new ones.
  @override
  set config(ApiConfig value) => _config = value;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_config.apiKey.isNotEmpty) 'Authorization': 'Bearer ${_config.apiKey}',
      };

  /// The models the endpoint exposes.
  ///
  /// A `404`/`405` reply means the endpoint does not implement model
  /// discovery; it is reported as [ApiException] with the
  /// `modelsUnsupported` key so the caller can fall back to manual entry.
  @override
  Future<List<AiModel>> listModels() async {
    final uri = ApiBaseUrl.modelsUri(_config.baseUrl);

    final response = await _withRetry(() async {
      try {
        final response = await _client.get(uri, headers: _headers).timeout(_config.timeout);

        // The status check lives inside the retried action, otherwise a
        // transient 429 or 5xx would never be retried.
        if (response.statusCode < 200 || response.statusCode >= 300) {
          final statusCode = response.statusCode;
          throw ApiException(
            statusCode: statusCode,
            errorKey: (statusCode == 404 || statusCode == 405) ? ApiErrorKey.modelsUnsupported : null,
            serverMessage: _parseServerMessage(response.body),
          );
        }

        return response;
      } on ApiException {
        rethrow;
      } catch (error) {
        throw _asApiException(error);
      }
    });

    return _parseModels(response.body);
  }

  /// Streams a chat completion, yielding incremental message chunks.
  @override
  Stream<ChatMessage> chatStream(
    List<ChatMessage> messages, {
    required Chat chat,
  }) async* {
    final request = await ChatCompletionRequest.fromChat(chat, messages: messages, stream: true);
    final uri = ApiBaseUrl.chatCompletionsUri(_config.baseUrl);

    final response = await _sendWithFallback(uri, request);

    final contentType = response.headers['content-type'] ?? '';
    if (!contentType.contains('text/event-stream')) {
      // Some servers answer a streaming request with a single JSON document.
      final body = await response.stream.bytesToString();
      yield ChatMessage.fromCompletion(_decodeCompletion(body));
      return;
    }

    yield* _parseEventStream(
      // A server that stops sending without closing the connection would
      // otherwise keep the UI waiting forever.
      response.stream.timeout(
        _config.timeout,
        onTimeout: (sink) => sink.addError(ApiException(errorKey: ApiErrorKey.timeout)),
      ),
    );
  }

  /// Sends the request and falls back to the bare form once.
  ///
  /// Some OpenAI-compatible servers refuse the optional sampling parameters
  /// with a `400`, even though the request itself is valid. The bare request
  /// satisfies the OpenAI schema, so it is tried before the failure is
  /// reported: the user keeps a working chat instead of an error.
  Future<http.StreamedResponse> _sendWithFallback(
    Uri uri,
    ChatCompletionRequest request,
  ) async {
    try {
      return await _withRetry(() => _sendStreamRequest(uri, request));
    } on ApiException catch (error) {
      if (error.statusCode != 400 || request.parameters.isEmpty) rethrow;

      return _withRetry(() => _sendStreamRequest(uri, request.withoutParameters()));
    }
  }

  Future<http.StreamedResponse> _sendStreamRequest(
    Uri uri,
    ChatCompletionRequest request,
  ) async {
    final httpRequest = http.Request('POST', uri);
    httpRequest.headers.addAll(_headers);
    httpRequest.headers['Accept'] = 'text/event-stream';
    httpRequest.body = json.encode(request.toJson());

    try {
      final response = await _client.send(httpRequest).timeout(_config.timeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        // The reason of the refusal is in the body of the failed response.
        final body = await response.stream.bytesToString();

        throw ApiException(
          statusCode: response.statusCode,
          serverMessage: _parseServerMessage(body),
        );
      }

      return response;
    } on ApiException {
      rethrow;
    } catch (error) {
      throw _asApiException(error);
    }
  }

  /// Reads the reason of a failed request from the response body.
  ///
  /// Only the `message` of a structured JSON error object is used: the body
  /// is controlled by the server, so nothing else may reach the screen. The
  /// text is reduced to a single short line, and the API key is masked
  /// because the endpoint could echo it back.
  String? _parseServerMessage(String body) {
    if (body.isEmpty) return null;

    dynamic decoded;
    try {
      decoded = json.decode(body);
    } catch (_) {
      return null;
    }

    if (decoded is! Map) return null;

    final error = decoded['error'];

    final Object? message = error is Map
        ? error['message']
        : error is String
            ? error
            : decoded['message'];

    if (message is! String) return null;

    return _maskKey(_singleLine(message));
  }

  /// Reduces a server message to one short, printable line.
  String _singleLine(String message) {
    // Control characters would break the layout of the error line.
    final cleaned = message.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ').trim();

    if (cleaned.length <= 300) return cleaned;

    return '${cleaned.substring(0, 300)}…';
  }

  /// Masks the API key in a text the server sent back.
  String _maskKey(String text) {
    final apiKey = _config.apiKey;
    if (apiKey.isEmpty) return text;

    return text.replaceAll(apiKey, '***');
  }

  /// Maps a transport failure onto the stable error identifiers.
  ///
  /// Every request path funnels its failures through here, so that the
  /// timeout, the TLS and the network cases are reported the same way
  /// everywhere.
  ApiException _asApiException(Object error) {
    if (error is TimeoutException) {
      return ApiException(errorKey: ApiErrorKey.timeout);
    }

    // A failed handshake is a TLS failure.
    if (error is TlsException) {
      return ApiException(errorKey: ApiErrorKey.tls);
    }

    if (error is SocketException || error is http.ClientException) {
      return ApiException(errorKey: ApiErrorKey.network);
    }

    return ApiException(errorKey: ApiErrorKey.generic);
  }

  /// Parses the server-sent events of a streaming completion.
  Stream<ChatMessage> _parseEventStream(Stream<List<int>> stream) async* {
    // SSE 以空行分隔事件，每条事件的载荷在 `data:` 行里。
    // 网络分片与行边界并不对齐，因此没有以换行符结尾的最后一段必须缓存到下一片。
    final buffer = StringBuffer();

    await for (final chunk in stream.transform(utf8.decoder)) {
      final lines = (buffer.toString() + chunk).split('\n');
      buffer.clear();

      final pending = lines.removeLast();

      for (final line in lines) {
        final event = _parseEventLine(line);

        final message = event.message;
        if (message != null) {
          yield message;
        }

        // 结束标记之后的内容不属于本次回答。部分服务端发出标记后并不
        // 关闭连接，继续等待会让回答完成后界面仍停在“正在生成”，直到
        // 超时才报错。
        if (event.done) return;
      }

      buffer.write(pending);
    }

    // 流结束，冲刷残留（服务端可能没有结尾换行符）。
    final message = _parseEventLine(buffer.toString()).message;
    if (message != null) {
      yield message;
    }
  }

  /// Parses a single SSE line; anything that is not a `data:` payload is
  /// ignored, and malformed payloads are dropped without breaking the stream.
  ///
  /// The `[DONE]` marker reports [done] so the caller can stop reading.
  ({ChatMessage? message, bool done}) _parseEventLine(String line) {
    var trimmed = line.trim();
    if (!trimmed.startsWith('data:')) return (message: null, done: false);

    trimmed = trimmed.substring('data:'.length).trim();
    if (trimmed.isEmpty) return (message: null, done: false);

    // 流的结束标记。
    if (trimmed == '[DONE]') return (message: null, done: true);

    try {
      final decoded = json.decode(trimmed);
      if (decoded is! Map<String, dynamic>) return (message: null, done: false);
      return (message: ChatMessage.fromDelta(decoded), done: false);
    } catch (_) {
      return (message: null, done: false);
    }
  }

  /// Reads the model list from a `/models` response.
  ///
  /// The canonical shape is `{"data": [{"id": "..."}]}`. The common
  /// variants `models`, `result` and a bare top-level array are accepted too.
  List<AiModel> _parseModels(String body) {
    final decoded = _decodeJson(body);

    List<dynamic> entries;
    if (decoded is List) {
      entries = decoded;
    } else if (decoded is Map) {
      final data = decoded['data'] ?? decoded['models'] ?? decoded['result'];
      entries = data is List ? data : const [];
    } else {
      // A scalar payload carries no models.
      entries = const [];
    }

    final models = <AiModel>[];
    final seen = <String>{};

    for (final entry in entries) {
      if (entry is String) {
        if (entry.isNotEmpty && seen.add(entry)) {
          models.add(AiModel(id: entry));
        }
        continue;
      }

      if (entry is! Map) continue;

      // The keys of an untrusted payload are not guaranteed to be strings.
      final model = AiModel.fromJson({
        for (final key in entry.keys) key.toString(): entry[key],
      });
      if (model.id.isEmpty) continue;
      if (!seen.add(model.id)) continue;

      models.add(model);
    }

    return models;
  }

  Map<String, dynamic> _decodeJsonObject(String body) {
    final decoded = _decodeJson(body);

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    throw ApiException(errorKey: ApiErrorKey.invalidResponse);
  }

  /// Decodes a non-streamed completion response.
  ///
  /// A `200` whose body carries no choice is not a completion (an error
  /// object, an empty page); turning it into an empty assistant message would
  /// look like the model answered nothing.
  Map<String, dynamic> _decodeCompletion(String body) {
    final decoded = _decodeJsonObject(body);

    final choices = decoded['choices'];
    if (choices is! List || choices.isEmpty) {
      throw ApiException(errorKey: ApiErrorKey.invalidResponse);
    }

    return decoded;
  }

  dynamic _decodeJson(String body) {
    try {
      return json.decode(body);
    } on FormatException {
      throw ApiException(errorKey: ApiErrorKey.invalidResponse);
    }
  }

  /// Runs [action], retrying transient failures with a short backoff.
  Future<T> _withRetry<T>(Future<T> Function() action) async {
    for (var attempt = 1; ; attempt++) {
      try {
        return await action();
      } on ApiException catch (error) {
        if (!_isRetryable(error) || attempt >= _maxAttempts) rethrow;

        await Future.delayed(Duration(milliseconds: 400 * attempt));
      }
    }
  }

  /// Only failures that may resolve on their own are worth retrying.
  bool _isRetryable(ApiException error) {
    final statusCode = error.statusCode;
    if (statusCode != null) {
      return statusCode == 408 ||
          statusCode == 429 ||
          (statusCode >= 500 && statusCode < 600);
    }

    return error.errorKey == ApiErrorKey.timeout || error.errorKey == ApiErrorKey.network;
  }
}
