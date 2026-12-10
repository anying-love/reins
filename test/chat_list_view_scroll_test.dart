import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:reins/Models/chat_message.dart';
import 'package:reins/Pages/chat_page/subwidgets/chat_list_view.dart';
import 'package:reins/l10n/app_localizations.dart';

class _Signal extends ChangeNotifier {
  void fire() => notifyListeners();
}

/// Builds a paragraph of [lines] lines, so a message can be made taller or
/// shorter by a known amount.
String paragraph(int lines) =>
    List.generate(lines, (line) => 'A line of prose that wraps around the '
        'width of a phone screen and takes room $line.').join('\n\n');

void main() {
  late List<ChatMessage> messages;
  late ChatMessage newest;
  late StateSetter setMessages;
  late ScrollPosition position;

  /// Pumps a chat of [historyCount] short messages with a long answer on top.
  Future<void> pumpChat(WidgetTester tester, {int historyCount = 30}) async {
    messages = <ChatMessage>[
      for (var i = 0; i < historyCount; i++)
        ChatMessage(
          i.isEven ? 'a short question $i' : 'a short answer $i',
          id: 'm$i',
          role: i.isEven ? ChatMessageRole.user : ChatMessageRole.assistant,
        ),
      ChatMessage('write me a long function',
          id: 'ask', role: ChatMessageRole.user),
      ChatMessage(paragraph(8), id: 'answer', role: ChatMessageRole.assistant),
    ];
    newest = messages.last;

    final signal = _Signal();
    final generationStarts = StreamController<void>.broadcast();
    addTearDown(generationStarts.close);

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            setMessages = setState;
            return ChatListView(
              messages: List.of(messages),
              isAwaitingReply: false,
              generationStarts: generationStarts.stream,
              streamingContent: signal,
            );
          },
        ),
      ),
    ));
    await tester.pumpAndSettle();

    position = tester
        .stateList<ScrollableState>(find.descendant(
          of: find.byType(CustomScrollView).first,
          matching: find.byType(Scrollable),
        ))
        .first
        .position;
  }

  /// Re-renders the newest message with [content].
  Future<void> resizeNewest(WidgetTester tester, String content) async {
    setMessages(() => newest.content = content);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('a shorter newest message does not pull the reader to the bottom',
      (tester) async {
    await pumpChat(tester);

    // The answer ends up shorter than it was, which is what a collapsed
    // thought block or a code card folded back into single lines does. The
    // reader is still at the bottom, where the offset does not move.
    expect(position.pixels, 0);
    await resizeNewest(tester, paragraph(2));

    // Now they swipe towards the older messages.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
    await tester.pumpAndSettle();

    // The measurement of that earlier layout must not be waiting here: it
    // used to be replayed on every change of the dimensions and pinned the
    // reader to the newest message.
    expect(position.pixels, greaterThan(300));
  });

  testWidgets('a reader in the history holds their place while the answer grows',
      (tester) async {
    await pumpChat(tester);

    position.jumpTo(600);
    await tester.pumpAndSettle();
    final before = position.pixels;

    // The answer is still being written and gains a screen of text. In a
    // reversed list that pushes the history away from the bottom, so the
    // offset has to follow or the reader watches the text slide away.
    await resizeNewest(tester, paragraph(30));

    expect(position.pixels, greaterThan(before + 100));
  });

  testWidgets('a reader who follows the answer stays at the bottom',
      (tester) async {
    await pumpChat(tester);

    expect(position.pixels, 0);
    await resizeNewest(tester, paragraph(30));

    expect(position.pixels, 0);
  });
}
