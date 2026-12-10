import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:reins/l10n/app_localizations.dart';

class ChatTextField extends StatefulWidget {
  final TextEditingController? controller;
  final void Function()? onEditingComplete;
  final Widget attachmentButton;
  final Widget modelSelector;
  final Widget sendButton;

  const ChatTextField({
    super.key,
    this.controller,
    this.onEditingComplete,
    required this.attachmentButton,
    required this.modelSelector,
    required this.sendButton,
  });

  @override
  State<ChatTextField> createState() => _ChatTextFieldState();
}

class _ChatTextFieldState extends State<ChatTextField> {
  static final _textFieldBucket = PageStorageBucket();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Restoring the text notifies the controller listeners, so the view
      // model picks the restored value up on its own.
      widget.controller?.text = _readTextFieldState();
    });
  }

  @override
  void deactivate() {
    _writeTextFieldState(widget.controller?.text ?? '');
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        SingleActivator(LogicalKeyboardKey.enter, shift: true): () {
          widget.controller?.text += '\n';
        },
      },
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
              child: TextField(
                controller: widget.controller,
                onEditingComplete: widget.onEditingComplete,
                decoration: InputDecoration(
                  hintText: l10n.chatPromptLabel,
                  hintStyle: TextStyle(color: colors.onSurfaceVariant),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                minLines: 1,
                maxLines: 5,
                textAlignVertical: TextAlignVertical.top,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: _textInputAction,
                onTapOutside: (PointerDownEvent event) {
                  FocusManager.instance.primaryFocus?.unfocus();
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Divider(
                height: 1,
                thickness: 1,
                color: colors.outlineVariant.withValues(alpha: 0.35),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
              child: Row(
                children: [
                  widget.attachmentButton,
                  const SizedBox(width: 8),
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: widget.modelSelector,
                    ),
                  ),
                  const SizedBox(width: 8),
                  widget.sendButton,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  TextInputAction get _textInputAction {
    return Platform.isIOS || Platform.isAndroid
        ? TextInputAction.newline
        : TextInputAction.send;
  }

  String _readTextFieldState() {
    return _textFieldBucket.readState(context, identifier: widget.key) ?? '';
  }

  void _writeTextFieldState(String text) {
    if (widget.key == null) return;
    _textFieldBucket.writeState(context, text, identifier: widget.key);
  }
}
