import 'dart:async';

import 'package:flutter/material.dart';
import 'package:reins/Models/chat_message.dart';
import 'package:shimmer/shimmer.dart';

import 'chat_bubble/chat_bubble.dart';
import 'package:reins/Utils/observe_size.dart';
import 'package:reins/l10n/app_localizations.dart';
import 'package:reins/Utils/retained_position_scroll_physics.dart';

class ChatListView extends StatefulWidget {
  final List<ChatMessage> messages;
  final bool isAwaitingReply;
  final Widget? error;
  final double? bottomPadding;

  /// Emits when a new answer starts streaming.
  final Stream<void> generationStarts;

  /// The signal that the content of the streaming message changed.
  ///
  /// Only the bubble of the streaming message listens to it, so a token
  /// rebuilds that bubble and nothing else.
  final Listenable streamingContent;

  /// The id of the message that is streaming right now.
  final String? streamingMessageId;

  /// Whether the chat holds messages that are not on the screen yet.
  final bool hasOlderMessages;

  /// Whether the older messages are being loaded right now.
  final bool isLoadingMore;

  /// Loads the messages that come before the ones on the screen.
  final VoidCallback? onLoadOlderMessages;

  const ChatListView({
    super.key,
    required this.messages,
    required this.isAwaitingReply,
    required this.generationStarts,
    required this.streamingContent,
    this.streamingMessageId,
    this.hasOlderMessages = false,
    this.isLoadingMore = false,
    this.onLoadOlderMessages,
    this.error,
    this.bottomPadding,
  });

  @override
  State<ChatListView> createState() => _ChatListViewState();
}

class _ChatListViewState extends State<ChatListView> {
  final ScrollController _scrollController = ScrollController();
  bool _isScrollToBottomButtonVisible = false;

  final _messageSizeProxy = WidgetSizeProxy();

  StreamSubscription<void>? _generationSubscription;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(() {
      _updateScrollToBottomButtonVisibility();
    });

    _generationSubscription = widget.generationStarts.listen(
      (_) => _scrollToBottom(),
    );
  }

  @override
  void didUpdateWidget(covariant ChatListView oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Add to the post frame callback to ensure that the scroll offset is
    // read after the widget has been updated.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Update the button visibility when the user switches chats,
      // regenerates a message or delete a message.
      _updateScrollToBottomButtonVisibility();

      // The list grew, so the older messages may be within reach now.
      _loadOlderMessagesWhenNeeded();
    });
  }

  @override
  void dispose() {
    unawaited(_generationSubscription?.cancel());
    _scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        CustomScrollView(
          controller: _scrollController,
          reverse: true,
          physics: RetainedPositionScrollPhysics(
            widgetSizeProxy: _messageSizeProxy,
          ),
          slivers: [
            if (widget.bottomPadding != null)
              SliverToBoxAdapter(child: SizedBox(height: widget.bottomPadding)),
            if (widget.error != null) SliverToBoxAdapter(child: widget.error),
            if (widget.isAwaitingReply)
              SliverToBoxAdapter(
                child: Shimmer.fromColors(
                  // TODO: Play with the colors to make it look better
                  baseColor: Theme.of(context).colorScheme.onPrimary,
                  highlightColor: Theme.of(context).colorScheme.onSurface,
                  period: const Duration(milliseconds: 2500),
                  child: ListTile(
                    title: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Text(
                        AppLocalizations.of(context).chatThinkingIndicator,
                      ),
                    ),
                  ),
                ),
              ),
            SliverList.builder(
              key: widget.key,
              itemCount: widget.messages.length,
              itemBuilder: (context, index) {
                final message =
                    widget.messages[widget.messages.length - index - 1];

                // Only the message that is written right now follows the
                // stream; the other bubbles keep what they have.
                final isStreaming = message.id == widget.streamingMessageId;

                final bubble = ChatBubble(
                  key: ValueKey(message.id),
                  message: message,
                  isStreaming: isStreaming,
                  streamingContent: isStreaming
                      ? widget.streamingContent
                      : null,
                );

                if (index == 0) {
                  return ObserveSize(
                    key: Key(message.id),
                    onSizeChanged: _onMessageSizeChanged,
                    child: bubble,
                  );
                }

                return bubble;
              },
            ),
            // The list is reversed, so the last sliver holds the oldest
            // messages. The loader sits above them. It only shows while the
            // messages are read, so that it does not keep the screen busy
            // the whole time.
            if (widget.isLoadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (_isScrollToBottomButtonVisible)
          IconButton(
            onPressed: _scrollToBottom,
            icon: const Icon(Icons.arrow_downward_rounded),
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.onInverseSurface,
            ),
          ),
      ],
    );
  }

  /// Reports the height the newest message gained or lost.
  ///
  /// The first layout of a message has no previous size to compare with and
  /// reports nothing: the message did not shift the history, it appeared in
  /// it.
  void _onMessageSizeChanged(Size? previousSize, Size currentSize) {
    if (previousSize == null) return;

    _messageSizeProxy.reportHeightChange(
      currentSize.height - previousSize.height,
    );
  }

  void _updateScrollToBottomButtonVisibility() {
    // 滚动控制器尚未挂载到 ScrollPosition 时访问 position 会抛 StateError，
    // 例如首帧布局之前或页面刚被销毁时。
    if (!_scrollController.hasClients) {
      return;
    }

    final pixels = _scrollController.position.pixels;

    if (pixels > 100 && !_isScrollToBottomButtonVisible) {
      setState(() {
        _isScrollToBottomButtonVisible = true;
      });
    }

    if (pixels < 100 && _isScrollToBottomButtonVisible) {
      setState(() {
        _isScrollToBottomButtonVisible = false;
      });
    }

    _loadOlderMessagesWhenNeeded();
  }

  /// Loads the older messages when the user reaches the oldest end of the
  /// list.
  ///
  /// The list is reversed, so the oldest messages are at the far end of the
  /// scrollable area.
  void _loadOlderMessagesWhenNeeded() {
    if (!widget.hasOlderMessages) return;
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    // The messages are loaded before the end is reached, so the user does
    // not wait for them.
    if (position.pixels < position.maxScrollExtent - 200) return;

    widget.onLoadOlderMessages?.call();
  }

  void _scrollToBottom() {
    // The controller is not attached to a scroll position before the first
    // layout, and the generation notification can arrive before that.
    // Animating an unattached controller throws a StateError.
    if (!_scrollController.hasClients) {
      return;
    }

    _scrollController.animateTo(
      0.0,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
    );
  }
}
