import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reins/Pages/chat_page/subwidgets/chat_bubble/chat_bubble_code_block.dart';
import 'package:reins/Utils/code_highlighter.dart';
import 'package:reins/l10n/app_localizations.dart';

void main() {
  /// The tokens of a source text, labeled by what they stand for.
  List<(CodeTokenKind, String)> tokens(String source, String language) {
    return CodeHighlighter.tokenize(source, language: language)
        .map((token) => (token.kind, token.text))
        .toList();
  }

  group('CodeHighlighter', () {
    test('keeps the source text', () {
      const source = 'void main() {\n  print("hi");\n}';

      final span = CodeHighlighter.highlight(
        source,
        language: 'dart',
        theme: CodeHighlightTheme.light(),
        baseStyle: const TextStyle(fontSize: 14),
      );

      expect(span.toPlainText(), source);
    });

    test('marks the keywords, the strings and the comments of dart', () {
      final labels = tokens(
        'final answer = 42; // the answer\nvar text = "hello";',
        'dart',
      );

      expect(labels, contains((CodeTokenKind.keyword, 'final')));
      expect(labels, contains((CodeTokenKind.keyword, 'var')));
      expect(labels, contains((CodeTokenKind.number, '42')));
      expect(labels, contains((CodeTokenKind.comment, '// the answer')));
      expect(labels, contains((CodeTokenKind.string, '"hello"')));
    });

    test('marks the types of a language', () {
      final labels = tokens('String name = "x";', 'dart');

      expect(labels, contains((CodeTokenKind.type, 'String')));
    });

    test('does not read a comment inside a string', () {
      final labels = tokens('var url = "https://example.com";', 'dart');

      expect(labels, contains((CodeTokenKind.string, '"https://example.com"')));
      expect(
        labels.where((label) => label.$1 == CodeTokenKind.comment),
        isEmpty,
      );
    });

    test('does not end a string at an escaped quote', () {
      final labels = tokens(r'var a = "say \"hi\"";', 'dart');

      expect(labels, contains((CodeTokenKind.string, r'"say \"hi\""')));
    });

    test('marks the triple quoted blocks of python', () {
      final labels = tokens(
        'def f():\n    """doc"""\n    return 1',
        'python',
      );

      expect(labels, contains((CodeTokenKind.keyword, 'def')));
      expect(labels, contains((CodeTokenKind.string, '"""doc"""')));
      expect(labels, contains((CodeTokenKind.number, '1')));
    });

    test('marks the keys of a json file', () {
      final labels = tokens('{"name": "reins"}', 'json');

      expect(labels, contains((CodeTokenKind.attribute, '"name"')));
      expect(labels, contains((CodeTokenKind.string, '"reins"')));
    });

    test('marks the tags and the attributes of html', () {
      final labels = tokens('<a href="https://x.dev">t</a>', 'html');

      expect(labels, contains((CodeTokenKind.tag, '<a')));
      expect(labels, contains((CodeTokenKind.attribute, 'href')));
      expect(labels, contains((CodeTokenKind.string, '"https://x.dev"')));
    });

    test('marks the properties of a style sheet', () {
      final labels = tokens('.a { color: red; }', 'css');

      expect(labels, contains((CodeTokenKind.property, 'color')));
    });

    test('matches the sql keywords without their case', () {
      final labels = tokens('select * from t', 'sql');

      expect(labels, contains((CodeTokenKind.keyword, 'select')));
      expect(labels, contains((CodeTokenKind.keyword, 'from')));
    });

    test('marks the variables of a shell', () {
      final labels = tokens('echo \$HOME', 'shell');

      expect(labels, contains((CodeTokenKind.variable, r'$HOME')));
    });

    test('leaves a language it does not know alone', () {
      const source = '+[>+<-]';

      final labels = tokens(source, 'brainfuck');

      expect(labels, [(CodeTokenKind.plain, source)]);
    });
  });

  group('CodeBlockBuilder', () {
    testWidgets('renders a fenced code block with its language', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          // The card of a code block labels its tools, so it reads the
          // localizations of the app.
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MarkdownBody(
              data: '```dart\nvoid main() {}\n```',
              builders: {'code': CodeBlockBuilder()},
            ),
          ),
        ),
      );

      expect(find.byType(CodeBlockWidget), findsOneWidget);

      final block = tester.widget<CodeBlockWidget>(
        find.byType(CodeBlockWidget),
      );
      expect(block.language, 'dart');
      expect(block.code.trim(), 'void main() {}');
    });

    testWidgets('leaves an inline code span alone', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownBody(
              data: 'an inline `code` span',
              builders: {'code': CodeBlockBuilder()},
            ),
          ),
        ),
      );

      expect(find.byType(CodeBlockWidget), findsNothing);
    });

    testWidgets('renders a code block without a language', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownBody(
              data: '```\nplain code\n```',
              builders: {'code': CodeBlockBuilder()},
            ),
          ),
        ),
      );

      // A block without a language carries no class, so it keeps the plain
      // style of the markdown renderer.
      expect(find.byType(CodeBlockWidget), findsNothing);
    });
  });
}
