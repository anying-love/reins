import 'package:flutter_test/flutter_test.dart';
import 'package:reins/Utils/chat_title.dart';
import 'package:reins/Utils/message_language.dart';

void main() {
  group('MessageLanguage.detect', () {
    test('detects Chinese', () {
      expect(
        MessageLanguage.detect('今天的天气怎么样？'),
        MessageLanguage.chinese,
      );
      expect(
        MessageLanguage.detect('帮我写一个 Flutter 的 ListView 组件'),
        MessageLanguage.chinese,
      );
    });

    test('detects English', () {
      expect(
        MessageLanguage.detect('How do I write a unit test in Flutter?'),
        MessageLanguage.english,
      );
      expect(
        MessageLanguage.detect('Please explain the difference between a and b'),
        MessageLanguage.english,
      );
    });

    test('detects French', () {
      expect(
        MessageLanguage.detect('Bonjour, comment allez-vous aujourd’hui ?'),
        MessageLanguage.french,
      );
      expect(
        MessageLanguage.detect('Peux-tu m’aider à écrire une fonction ?'),
        MessageLanguage.french,
      );
    });

    test('detects Portuguese', () {
      expect(
        MessageLanguage.detect('Olá, como posso criar um código em Dart?'),
        MessageLanguage.portuguese,
      );
      expect(
        MessageLanguage.detect('Você pode me ajudar com essa tarefa?'),
        MessageLanguage.portuguese,
      );
    });

    test('detects Indonesian', () {
      expect(
        MessageLanguage.detect('Halo, bagaimana cara menulis kode di Dart?'),
        MessageLanguage.indonesian,
      );
      expect(
        MessageLanguage.detect('Tolong bantu saya membuat program'),
        MessageLanguage.indonesian,
      );
    });

    test('detects Turkish', () {
      expect(
        MessageLanguage.detect('Merhaba, bu bir test nasıl çalışır?'),
        MessageLanguage.turkish,
      );
      expect(
        MessageLanguage.detect('Lütfen bana yardımcı olur musun?'),
        MessageLanguage.turkish,
      );
    });

    test('leaves a language it cannot name to the model', () {
      // Japanese, Korean and Cyrillic are not supported by the app, so the
      // prompt asks the model to follow the message instead.
      expect(
        MessageLanguage.detect('こんにちは、元気ですか？'),
        MessageLanguage.unknown,
      );
      expect(
        MessageLanguage.detect('안녕하세요, 어떻게 지내세요?'),
        MessageLanguage.unknown,
      );
      expect(
        MessageLanguage.detect('Привет, как дела?'),
        MessageLanguage.unknown,
      );
      expect(MessageLanguage.detect('   '), MessageLanguage.unknown);
    });
  });

  group('ChatTitle.fromMessage', () {
    test('keeps a short message as it is', () {
      expect(ChatTitle.fromMessage('Hello there'), 'Hello there');
    });

    test('collapses the line breaks of a message', () {
      expect(
        ChatTitle.fromMessage('First line\nsecond line'),
        'First line second line',
      );
    });

    test('drops a leading heading marker', () {
      expect(ChatTitle.fromMessage('# Heading title'), 'Heading title');
    });

    test('cuts a long message at a word boundary', () {
      final title = ChatTitle.fromMessage(
        'Please explain how the streaming pipeline keeps the user interface smooth',
      );

      expect(title.endsWith('…'), isTrue);
      expect(title.length, lessThanOrEqualTo(ChatTitle.maxLength + 1));
      expect(title.contains(' smooth'), isFalse);
    });

    test('cuts a long message without spaces at the full length', () {
      final title = ChatTitle.fromMessage('今'.padRight(80, '天'));

      expect(title.length, ChatTitle.maxLength + 1);
      expect(title.endsWith('…'), isTrue);
    });

    test('returns nothing for an empty message', () {
      expect(ChatTitle.fromMessage('   '), isEmpty);
    });
  });
}
