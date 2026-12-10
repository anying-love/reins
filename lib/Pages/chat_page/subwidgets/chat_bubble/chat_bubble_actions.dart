import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:reins/Models/chat_message.dart';
import 'package:reins/Providers/chat_provider.dart';
import 'package:reins/l10n/app_localizations.dart';

import 'chat_bubble_bottom_sheet.dart';

class ChatBubbleActions {
  final ChatMessage message;

  ChatBubbleActions(this.message);

  void handleCopy(BuildContext context) {
    unawaited(Clipboard.setData(ClipboardData(text: message.content)));

    // A copy that gives no sign of itself leaves the reader wondering
    // whether the clipboard holds what they asked for.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).chatCopied)),
    );
  }

  void handleSelectText(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    unawaited(
      showModalBottomSheet(
        context: context,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        isScrollControlled: true,
        builder: (context) {
          return ChatBubbleBottomSheet(
            title: l10n.chatSelectText,
            child: SelectableText(
              message.content,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          );
        },
      ),
    );
  }

  void handleRegenerate(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    unawaited(chatProvider.regenerateMessage(message));
  }

  void handleEdit(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final l10n = AppLocalizations.of(context);

    unawaited(
      showModalBottomSheet(
        context: context,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
        builder: (context) {
          String textFieldText = message.content;

          return ChatBubbleBottomSheet(
            title: l10n.chatEditMessage,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.appCancel),
              ),
              TextButton(
                onPressed: () async {
                  if (textFieldText.isNotEmpty) {
                    await chatProvider.updateMessage(
                      message,
                      newContent: textFieldText,
                    );
                    if (context.mounted) Navigator.pop(context, textFieldText);
                  }
                },
                child: Text(l10n.appSave),
              ),
            ],
            child: TextFormField(
              initialValue: textFieldText,
              onChanged: (value) => textFieldText = value,
              autofocus: true,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(border: OutlineInputBorder()),
            ),
          );
        },
      ),
    );
  }

  void handleDelete(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final l10n = AppLocalizations.of(context);

    unawaited(
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(l10n.chatDeleteMessageTitle),
            content: Text(l10n.chatActionUndoable),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.appCancel),
              ),
              TextButton(
                onPressed: () async {
                  await chatProvider.deleteMessage(message);
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(
                  l10n.appDelete,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
