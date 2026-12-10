import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:reins/Constants/constants.dart';
import 'package:reins/Extensions/markdown_stylesheet_extension.dart';
import 'package:reins/Utils/code_highlighter.dart';
import 'package:reins/l10n/app_localizations.dart';

/// Renders a fenced code block of an answer.
///
/// The language of the block is taken from the `language-*` class that the
/// markdown parser puts on the code element. A code span without a language
/// is an inline code and keeps the default rendering of the markdown
/// renderer.
class CodeBlockBuilder extends MarkdownElementBuilder {
  CodeBlockBuilder({this.highlight = true});

  /// Whether the code is colored.
  ///
  /// It is switched off while an answer is still being written: the
  /// highlighter would run again for every token of the answer, and that
  /// costs more than the answer itself.
  final bool highlight;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final language = _languageOf(element);

    // An inline code span carries no language.
    if (language == null) return null;

    return CodeBlockWidget(
      code: element.textContent,
      language: language,
      highlight: highlight,
    );
  }

  /// The language of the code element, if it names one.
  static String? _languageOf(md.Element element) {
    final className = element.attributes['class'];

    if (className == null || !className.startsWith('language-')) return null;

    final language = className.substring('language-'.length).trim();

    return language.isEmpty ? null : language;
  }
}

/// Whether code blocks wrap their lines instead of scrolling sideways.
///
/// A session preference: the reader flips it once on any block and every
/// block follows through the [ValueListenableBuilder] of its body. It is
/// kept out of the settings box on purpose, because the way one reads a
/// single answer rarely has to survive a restart of the app.
final ValueNotifier<bool> _wrapLines = ValueNotifier(false);

/// A code block on a card, with its language and its tools on top.
///
/// Long lines scroll sideways by default and the thumb of the scrollbar
/// stays visible at rest, so a clipped line reads as scrollable instead of
/// as lost text. One tap on the wrap button turns every block to soft
/// wrapped lines.
class CodeBlockWidget extends StatefulWidget {
  const CodeBlockWidget({
    super.key,
    required this.code,
    required this.language,
    this.highlight = true,
  });

  /// The source of the block.
  final String code;

  /// The language the source is written in.
  final String language;

  /// Whether the code is colored.
  final bool highlight;

  @override
  State<CodeBlockWidget> createState() => _CodeBlockWidgetState();
}

class _CodeBlockWidgetState extends State<CodeBlockWidget> {
  /// The size of the code font.
  ///
  /// Smaller than the body text, so a line of code fits more of its
  /// content on the width of a phone screen.
  static const double _codeFontSize = 13;

  /// The controller of the horizontal scrolling.
  ///
  /// The scrollbar needs the controller of the view it belongs to, so the
  /// view owns it.
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context),
          ValueListenableBuilder<bool>(
            valueListenable: _wrapLines,
            builder: (context, wrap, _) => _buildBody(context, wrap),
          ),
        ],
      ),
    );
  }

  /// The top bar: the language of the block and its two tools.
  Widget _buildHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 4, top: 4, bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              widget.language,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                fontFamily: AppConstants.kodeMonoFont,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: _wrapLines,
            builder: (context, wrap, _) => IconButton(
              onPressed: () => _wrapLines.value = !wrap,
              icon: Icon(wrap ? Icons.unfold_less : Icons.wrap_text),
              tooltip: wrap ? l10n.codeScrollLines : l10n.codeWrapLines,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: EdgeInsets.zero,
              iconSize: 18,
            ),
          ),
          IconButton(
            onPressed: () => _copyCode(context),
            icon: const Icon(Icons.copy_outlined),
            tooltip: l10n.chatCopy,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            padding: EdgeInsets.zero,
            iconSize: 18,
          ),
        ],
      ),
    );
  }

  /// The source, scrolling sideways or wrapped into the width of the card.
  Widget _buildBody(BuildContext context, bool wrap) {
    final styleSheet = context.markdownStyleSheet;

    final baseStyle = (styleSheet.code ?? const TextStyle()).copyWith(
      fontFamily: AppConstants.sourceCodeProFont,
      fontSize: _codeFontSize,
    );

    final span = widget.highlight
        ? CodeHighlighter.highlight(
            widget.code,
            language: widget.language,
            theme: CodeHighlightTheme.of(Theme.of(context).brightness),
            baseStyle: baseStyle,
          )
        : TextSpan(style: baseStyle, text: widget.code);

    // Wrapping follows from the width the text gets: inside the sideways
    // scroller the width is unbounded and the lines stay whole, outside of
    // it they fold into the width of the card.
    final text = SelectableText.rich(
      span,
      textScaler: styleSheet.textScaler,
    );

    const padding = EdgeInsets.fromLTRB(12, 0, 12, 12);

    if (wrap) return Padding(padding: padding, child: text);

    // The thumb stays visible at rest: a line that is clipped must read as
    // scrollable without the reader having to guess.
    return Padding(
      padding: padding,
      child: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          child: text,
        ),
      ),
    );
  }

  Future<void> _copyCode(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: widget.code));

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).chatCopied)),
    );
  }
}
