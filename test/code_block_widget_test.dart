import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:reins/Pages/chat_page/subwidgets/chat_bubble/chat_bubble_code_block.dart';
import 'package:reins/l10n/app_localizations.dart';

const _code = 'final greeting = "hello";\nprint(greeting);';

/// Pumps a [CodeBlockWidget] on a card-sized sheet of its own.
Future<void> _pumpBlock(
  WidgetTester tester, {
  double width = 320,
  String code = _code,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: CodeBlockWidget(code: code, language: 'dart'),
          ),
        ),
      ),
    ),
  );
}

/// The wrap preference outlives a single test, so every test that cares
/// starts from the scrolling mode it expects.
Future<void> _enterScrollMode(WidgetTester tester) async {
  if (tester.any(find.byIcon(Icons.unfold_less))) {
    await tester.tap(find.byIcon(Icons.unfold_less));
    await tester.pump();
  }
}

void main() {
  testWidgets('the card names its language and carries both tools', (tester) async {
    await _pumpBlock(tester);

    expect(find.text('dart'), findsOneWidget);
    expect(find.byIcon(Icons.wrap_text), findsOneWidget);
    expect(find.byIcon(Icons.copy_outlined), findsOneWidget);
  });

  testWidgets('the wrap button flips every block between scroll and wrap', (tester) async {
    await _pumpBlock(tester);
    await _enterScrollMode(tester);

    // Scrolling mode: a sideways scroller holds the source in whole lines.
    expect(find.byType(SingleChildScrollView), findsOneWidget);

    await tester.tap(find.byIcon(Icons.wrap_text));
    await tester.pump();

    // Wrapped mode: the scroller is gone and the lines fold into the card.
    expect(find.byType(SingleChildScrollView), findsNothing);

    await tester.tap(find.byIcon(Icons.unfold_less));
    await tester.pump();

    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('the copy button puts the source on the clipboard', (tester) async {
    String? copied;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });

    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await _pumpBlock(tester);
    await tester.tap(find.byIcon(Icons.copy_outlined));
    await tester.pump();

    expect(copied, _code);
  });

  testWidgets('a line longer than the card scrolls instead of overflowing', (tester) async {
    const longLine = 'final greeting = "hello world, this line is far wider than the card that holds it";';

    await _pumpBlock(tester, width: 320, code: longLine);
    await _enterScrollMode(tester);

    // The sample code is wider than 320px; the layout must stay clean.
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });
}
