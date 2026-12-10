import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';

import 'package:reins/Widgets/chat_app_bar.dart';
import 'package:reins/l10n/app_localizations.dart';

import 'chat_page_view_model.dart';
import 'subwidgets/subwidgets.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  // ViewModel reference
  late final ChatPageViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<ChatPageViewModel>();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // 让预置提示词跟随当前语言。
    _viewModel.updateLocalizations(AppLocalizations.of(context));
  }

  @override
  Widget build(BuildContext context) {
    // Subscribe to ViewModel changes
    context.watch<ChatPageViewModel>();

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (!ResponsiveBreakpoints.of(context).isMobile)
          ChatAppBar(), // If the screen is large, show the app bar
        Expanded(
          child: Stack(
            alignment: Alignment.bottomLeft,
            children: [_buildChatBody(), _buildChatFooter()],
          ),
        ),
        // TODO: Wrap with ConstrainedBox to limit the height
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: ChatTextField(
            key: ValueKey(_viewModel.currentChat?.id),
            controller: _viewModel.textFieldController,
            onEditingComplete: _sendMessage,
            attachmentButton: IconButton(
              icon: const Icon(Icons.add_rounded),
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              padding: EdgeInsets.zero,
              onPressed: _handleAttachmentButton,
            ),
            modelSelector: ModelDropdown(
              currentModel: _viewModel.currentModel,
              onSelected: (model) => _viewModel.selectModel(model),
            ),
            sendButton: _buildSendButton(),
          ),
        ),
      ],
    );
  }

  Widget _buildChatBody() {
    if (_viewModel.messages.isEmpty) return const SizedBox.expand();

    return ChatListView(
      key: PageStorageKey<String>(_viewModel.currentChat?.id ?? 'empty'),
      messages: _viewModel.messages,
      isAwaitingReply: _viewModel.isThinking,
      generationStarts: _viewModel.generationStarts,
      streamingContent: _viewModel.streamingContent,
      streamingMessageId: _viewModel.streamingMessageId,
      hasOlderMessages: _viewModel.hasOlderMessages,
      isLoadingMore: _viewModel.isLoadingOlderMessages,
      onLoadOlderMessages: _viewModel.loadOlderMessages,
      error: _viewModel.currentError != null
          ? ChatError(
              error: _viewModel.currentError!,
              onRetry: () => _viewModel.retryLastPrompt(),
            )
          : null,
      bottomPadding: _viewModel.hasImageAttachments
          ? MediaQuery.of(context).size.height * 0.15
          : null, // TODO: Calculate the height of attachments row
    );
  }

  Widget _buildChatFooter() {
    if (_viewModel.hasImageAttachments) {
      return ChatAttachmentRow(
        itemCount: _viewModel.imageFiles.length,
        itemBuilder: (context, index) {
          return ChatAttachmentImage(
            imageFile: _viewModel.imageFiles[index],
            onRemove: (imageFile) => _viewModel.removeImage(imageFile),
          );
        },
      );
    } else if (_viewModel.messages.isEmpty) {
      return ChatAttachmentRow(
        itemCount: _viewModel.presets.length,
        itemBuilder: (context, index) {
          final preset = _viewModel.presets[index];
          return ChatAttachmentPreset(
            preset: preset,
            onPressed: () async {
              _viewModel.setTextFieldValue(preset.prompt);
              await _sendMessage();
            },
          );
        },
      );
    } else {
      return const SizedBox();
    }
  }

  Widget _buildSendButton() {
    final colors = Theme.of(context).colorScheme;
    final isStreaming = _viewModel.isStreaming;
    final canSend = _viewModel.hasText && _viewModel.isApiConfigured;

    return IconButton(
      tooltip: isStreaming ? AppLocalizations.of(context).appCancel : null,
      onPressed: isStreaming
          ? _viewModel.cancelStreaming
          : canSend
          ? _sendMessage
          : null,
      style: IconButton.styleFrom(
        fixedSize: const Size(42, 42),
        backgroundColor: isStreaming ? colors.errorContainer : colors.primary,
        foregroundColor: isStreaming
            ? colors.onErrorContainer
            : colors.onPrimary,
        disabledBackgroundColor: colors.surfaceContainerHighest,
        disabledForegroundColor: colors.onSurfaceVariant,
        shape: const CircleBorder(),
      ),
      icon: Icon(
        isStreaming ? Icons.stop_rounded : Icons.arrow_upward_rounded,
        size: 22,
      ),
    );
  }

  Future<void> _sendMessage() async {
    await _viewModel.sendMessage(
      onModelSelectionRequired: _selectModelBeforeSending,
      onApiNotConfigured: () {},
    );
  }

  Future<void> _selectModelBeforeSending() async {
    final model = await showModelSelectionSheet(context);
    if (!mounted || model == null) return;
    await _viewModel.selectModel(model);
  }

  Future<void> _handleAttachmentButton() async {
    await _viewModel.pickImages(onPermissionDenied: _showPhotosDeniedAlert);
  }

  Future<void> _showPhotosDeniedAlert() async {
    final l10n = AppLocalizations.of(context);

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(l10n.chatPhotoPermissionTitle),
          content: Text(l10n.chatPhotoPermissionBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.appOk),
            ),
          ],
        );
      },
    );
  }
}
