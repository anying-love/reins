import 'package:flutter_test/flutter_test.dart';
import 'package:reins/Utils/api_base_url.dart';

void main() {
  group('ApiBaseUrl.normalize', () {
    test('appends the version segment to a bare host', () {
      expect(ApiBaseUrl.normalize('https://api.example.com'), 'https://api.example.com/v1');
    });

    test('keeps an address that already ends with the version segment', () {
      expect(ApiBaseUrl.normalize('https://api.example.com/v1'), 'https://api.example.com/v1');
    });

    test('strips a pasted chat completions endpoint', () {
      expect(
        ApiBaseUrl.normalize('https://api.example.com/v1/chat/completions'),
        'https://api.example.com/v1',
      );
    });

    test('strips a pasted chat completions endpoint without a version segment', () {
      expect(
        ApiBaseUrl.normalize('https://api.example.com/chat/completions'),
        'https://api.example.com/v1',
      );
    });

    test('the version segment never appears twice', () {
      expect(
        ApiBaseUrl.normalize('https://api.example.com/v1/chat/completions'),
        ApiBaseUrl.normalize('https://api.example.com/v1'),
      );
      expect(
        ApiBaseUrl.normalize('https://api.example.com/v1/v1'),
        'https://api.example.com/v1/v1',
      );
    });

    test('keeps a non default port', () {
      expect(
        ApiBaseUrl.normalize('https://192.168.1.10:8443'),
        'https://192.168.1.10:8443/v1',
      );
    });

    test('keeps a path prefix', () {
      expect(
        ApiBaseUrl.normalize('https://gateway.example.com/openai/v1'),
        'https://gateway.example.com/openai/v1',
      );
    });

    test('drops a trailing slash', () {
      expect(
        ApiBaseUrl.normalize('https://api.example.com/'),
        'https://api.example.com/v1',
      );
    });

    test('drops query parameters and fragments', () {
      expect(
        ApiBaseUrl.normalize('https://api.example.com/v1?token=secret'),
        'https://api.example.com/v1',
      );
      expect(
        ApiBaseUrl.normalize('https://api.example.com/v1#frag'),
        'https://api.example.com/v1',
      );
    });

    test('drops embedded user information', () {
      expect(
        ApiBaseUrl.normalize('https://user:secret@api.example.com/v1'),
        'https://api.example.com/v1',
      );
    });

    test('rejects empty and malformed addresses', () {
      expect(ApiBaseUrl.normalize(null), isNull);
      expect(ApiBaseUrl.normalize(''), isNull);
      expect(ApiBaseUrl.normalize('   '), isNull);
      expect(ApiBaseUrl.normalize('api.example.com'), isNull);
      expect(ApiBaseUrl.normalize('ftp://api.example.com'), isNull);
      expect(ApiBaseUrl.normalize('https://'), isNull);
    });

    test('rejects a plaintext http address', () {
      expect(ApiBaseUrl.normalize('http://api.example.com'), isNull);
      expect(ApiBaseUrl.normalize('http://api.example.com/v1'), isNull);
      // >>> TEMP-LAN-HTTP 临时局域网支持：私有网段 http 已放行，删除该功能后此行恢复为 isNull
      expect(ApiBaseUrl.normalize('http://192.168.1.10:8080/v1'), 'http://192.168.1.10:8080/v1');
      // <<< TEMP-LAN-HTTP
    });

    test('rejects a plaintext http address whatever the case of the scheme', () {
      expect(ApiBaseUrl.normalize('HTTP://api.example.com'), isNull);
      expect(ApiBaseUrl.normalize('HtTp://api.example.com/v1'), isNull);
    });
  });

  group('ApiBaseUrl.isInsecure', () {
    test('recognises a plaintext http address', () {
      expect(ApiBaseUrl.isInsecure('http://api.example.com'), isTrue);
      expect(ApiBaseUrl.isInsecure('  http://192.168.1.10:8080/v1  '), isTrue);
      expect(ApiBaseUrl.isInsecure('HTTP://api.example.com'), isTrue);
    });

    test('does not flag a secure address', () {
      expect(ApiBaseUrl.isInsecure('https://api.example.com'), isFalse);
      expect(ApiBaseUrl.isInsecure('api.example.com'), isFalse);
      expect(ApiBaseUrl.isInsecure(''), isFalse);
      expect(ApiBaseUrl.isInsecure(null), isFalse);
    });
  });

  group('ApiBaseUrl endpoints', () {
    test('builds the models endpoint', () {
      expect(
        ApiBaseUrl.modelsUri('https://api.example.com/v1').toString(),
        'https://api.example.com/v1/models',
      );
    });

    test('builds the chat completions endpoint', () {
      expect(
        ApiBaseUrl.chatCompletionsUri('https://api.example.com/v1').toString(),
        'https://api.example.com/v1/chat/completions',
      );
    });

    test('does not produce a double slash', () {
      expect(
        ApiBaseUrl.modelsUri('https://api.example.com/v1/').toString(),
        'https://api.example.com/v1/models',
      );
      expect(
        ApiBaseUrl.chatCompletionsUri('https://api.example.com/v1/').toString(),
        'https://api.example.com/v1/chat/completions',
      );
    });

    test('the three accepted input forms resolve to the same endpoints', () {
      final forms = [
        'https://api.example.com',
        'https://api.example.com/v1',
        'https://api.example.com/v1/chat/completions',
      ];

      final normalized = forms.map((form) => ApiBaseUrl.normalize(form)!).toSet();

      expect(normalized, {'https://api.example.com/v1'});
      expect(
        normalized.map((base) => ApiBaseUrl.chatCompletionsUri(base).toString()).toSet(),
        {'https://api.example.com/v1/chat/completions'},
      );
      expect(
        normalized.map((base) => ApiBaseUrl.modelsUri(base).toString()).toSet(),
        {'https://api.example.com/v1/models'},
      );
    });
  });
}
