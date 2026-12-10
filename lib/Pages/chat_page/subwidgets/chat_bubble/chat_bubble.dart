import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:reins/Constants/constants.dart';
import 'package:reins/Extensions/markdown_stylesheet_extension.dart';
import 'package:reins/Models/chat_message.dart';
import 'package:reins/Utils/external_url.dart';
import 'package:reins/l10n/app_localizations.dart';

import 'chat_bubble_actions.dart';
import 'chat_bubble_code_block.dart';
import 'chat_bubble_image.dart';
import 'chat_bubble_menu.dart';
import 'chat_bubble_think_block.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  /// Whether the message is the one that is streaming right now.
  final bool isStreaming;

  /// The signal that the content of the streaming message changed.
  ///
  /// It is `null` for a message that is not streaming.
  final Listenable? streamingContent;

  const ChatBubble({
    super.key,
    required this.message,
    this.isStreaming = false,
    this.streamingContent,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actions = ChatBubbleActions(message);

    return ChatBubbleMenu(
      menuChildren: [
        MenuItemButton(
          onPressed: () => actions.handleCopy(context),
          leadingIcon: Icon(Icons.copy_outlined),
          child: Text(l10n.chatCopy),
        ),
        MenuItemButton(
          onPressed: () => actions.handleSelectText(context),
          leadingIcon: Icon(Icons.select_all_outlined),
          child: Text(l10n.chatSelectText),
        ),
        MenuItemButton(
          onPressed: () => actions.handleRegenerate(context),
          leadingIcon: Icon(Icons.refresh_outlined),
          child: Text(l10n.chatRegenerate),
        ),
        Divider(),
        MenuItemButton(
          onPressed: () => actions.handleEdit(context),
          closeOnActivate: false,
          leadingIcon: Icon(Icons.edit_outlined),
          child: Text(l10n.chatEdit),
        ),
        MenuItemButton(
          onPressed: () => actions.handleDelete(context),
          leadingIcon: Icon(Icons.delete_outline),
          child: Text(l10n.appDelete),
        ),
      ],
      child: _ChatBubbleBody(
        message: message,
        isStreaming: isStreaming,
        streamingContent: streamingContent,
      ),
    );
  }
}

class _ChatBubbleBody extends StatelessWidget {
  final ChatMessage message;
  final bool isStreaming;
  final Listenable? streamingContent;

  const _ChatBubbleBody({
    required this.message,
    required this.isStreaming,
    required this.streamingContent,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 15.0),
      child: Column(
        spacing: 8,
        crossAxisAlignment: bubbleAlignment,
        children: [
          // If the message has an image attachment, display it
          if (message.images != null && message.images!.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: message.images!
                  .map((imageFile) => ChatBubbleImage(imageFile: imageFile))
                  .toList(),
            ),
          Container(
            padding: isSentFromUser
                ? const EdgeInsets.all(10.0)
                : const EdgeInsets.symmetric(horizontal: 12.0),
            constraints: BoxConstraints(
              maxWidth: isSentFromUser
                  ? MediaQuery.sizeOf(context).width * 0.8
                  : double.infinity,
            ),
            decoration: BoxDecoration(
              color: isSentFromUser
                  ? Theme.of(context).colorScheme.primaryContainer
                  : Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: _buildContent(context),
          ),
          Text(
            TimeOfDay.fromDateTime(message.createdAt.toLocal()).format(context),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// The rendered content of the message.
  ///
  /// A message that is streaming rebuilds on its own: the tokens of the
  /// answer must not rebuild the page and the other bubbles.
  Widget _buildContent(BuildContext context) {
    final listenable = streamingContent;

    if (listenable == null) {
      return _buildMarkdown(context);
    }

    return ListenableBuilder(
      listenable: listenable,
      builder: (context, _) => _buildMarkdown(context),
    );
  }

  Widget _buildMarkdown(BuildContext context) {
    return MarkdownBody(
      // The key follows the state of the answer, so the content is parsed
      // again once the answer is complete and the code blocks are colored.
      key: ValueKey(isStreaming),
      data: message.content,
      // Building the selection tree of a text that grows on every frame is
      // expensive, so selection comes back once the answer is complete (the
      // key above rebuilds the body when streaming ends).
      selectable: !isStreaming,
      softLineBreak: true,
      styleSheet: context.markdownStyleSheet.copyWith(
        code: const TextStyle(
          fontFamily: AppConstants.sourceCodeProFont,
        ),
      ),
      builders: {
        'think': ThinkBlockBuilder(),
        // The highlighter would run again for every token of an answer that
        // is still being written, so it waits until the answer is complete.
        'code': CodeBlockBuilder(highlight: !isStreaming),
      },
      extensionSet: md.ExtensionSet(
        <md.BlockSyntax>[
          ThinkBlockSyntax(),
          ...md.ExtensionSet.gitHubFlavored.blockSyntaxes
        ],
        <md.InlineSyntax>[
          md.EmojiSyntax(),
          ...md.ExtensionSet.gitHubFlavored.inlineSyntaxes
        ],
      ),
      onTapLink: (text, href, title) => openExternalUrl(href),
    );
  }

  /// Returns true if the message is sent from the user.
  bool get isSentFromUser => message.role == ChatMessageRole.user;

  /// Returns the alignment of the bubble.
  ///
  /// If the message is sent from the user, the alignment is [Alignment.centerRight].
  /// Otherwise, the alignment is [Alignment.centerLeft].
  CrossAxisAlignment get bubbleAlignment =>
      isSentFromUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
}
