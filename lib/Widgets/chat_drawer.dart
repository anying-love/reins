import 'package:flutter/material.dart';
import 'package:reins/Constants/constants.dart';
import 'package:reins/Providers/chat_provider.dart';
import 'package:reins/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';

import 'title_divider.dart';

class ChatDrawer extends StatelessWidget {
  const ChatDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const Expanded(child: ChatNavigationDrawer()),
            Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.fromLTRB(28, 16, 28, 10),
              child: IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () {
                  if (ResponsiveBreakpoints.of(context).isMobile) {
                    Navigator.pop(context);
                  }

                  Navigator.pushNamed(context, '/settings');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The list of the conversations.
///
/// The entries are built while the list scrolls, so a long history costs
/// nothing until it is scrolled through. The look is the one of the
/// Material navigation drawer: the selected entry sits in a colored pill.
class ChatNavigationDrawer extends StatelessWidget {
  const ChatNavigationDrawer({super.key});

  /// The number of entries that are not conversations.
  static const int _headerEntries = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Consumer<ChatProvider>(
      builder: (context, chatProvider, _) {
        final chats = chatProvider.chats;

        return Material(
          color: _backgroundColor(context),
          elevation: 1.0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: chats.length + _headerEntries,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(28, 16, 16, 10),
                  child: Text(
                    AppConstants.appName,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                );
              }

              if (index == 1) {
                return _ChatDrawerEntry(
                  icon: CircleAvatar(
                    backgroundImage: AssetImage(AppConstants.appIconPng),
                    radius: 16,
                  ),
                  label: const Text('Reins'),
                  selected: chatProvider.selectedDestination == 0,
                  onTap: () => _select(context, chatProvider, 0),
                );
              }

              if (index == 2) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(28, 16, 28, 10),
                  child: TitleDivider(title: l10n.drawerChats),
                );
              }

              final chat = chats[index - _headerEntries];

              // The first conversation sits at the destination 1, the one
              // that follows at the destination 2, and so on.
              final destination = index - _headerEntries + 1;

              return _ChatDrawerEntry(
                icon: const Icon(Icons.chat_outlined),
                selectedIcon: const Icon(Icons.chat),
                label: Text(
                  chat.title,
                  overflow: TextOverflow.ellipsis,
                ),
                selected: chatProvider.selectedDestination == destination,
                onTap: () => _select(context, chatProvider, destination),
              );
            },
          ),
        );
      },
    );
  }

  /// The background of the navigation drawer.
  Color _backgroundColor(BuildContext context) {
    final theme = NavigationDrawerTheme.of(context);

    return theme.backgroundColor ?? Theme.of(context).colorScheme.surfaceContainerLow;
  }

  void _select(
    BuildContext context,
    ChatProvider chatProvider,
    int destination,
  ) {
    chatProvider.destinationChatSelected(destination);

    if (ResponsiveBreakpoints.of(context).isMobile) {
      Navigator.pop(context);
    }
  }
}

/// An entry of the conversation list.
class _ChatDrawerEntry extends StatelessWidget {
  final Widget icon;
  final Widget? selectedIcon;
  final Widget label;
  final bool selected;
  final VoidCallback onTap;

  const _ChatDrawerEntry({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.selectedIcon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = NavigationDrawerTheme.of(context);
    final colors = Theme.of(context).colorScheme;

    final indicatorColor = theme.indicatorColor ?? colors.secondaryContainer;
    final indicatorShape = theme.indicatorShape ?? const StadiumBorder();
    final tileHeight = theme.tileHeight ?? 56.0;

    // The padding of a navigation drawer entry is not part of its theme.
    const tilePadding = EdgeInsets.symmetric(horizontal: 12.0);

    // The selected entry is read in the color of the pill it sits in.
    final foreground = selected ? colors.onSecondaryContainer : colors.onSurfaceVariant;

    // A theme that brings its own text style keeps it; only the default
    // style is colored like the navigation drawer of Material does.
    final themed = theme.labelTextStyle?.resolve(
      selected ? {WidgetState.selected} : const <WidgetState>{},
    );

    final labelStyle = themed ??
        (Theme.of(context).textTheme.labelLarge ?? const TextStyle())
            .copyWith(color: foreground);

    return Padding(
      padding: tilePadding,
      child: SizedBox(
        height: tileHeight,
        child: InkWell(
          onTap: onTap,
          customBorder: indicatorShape,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (selected)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: indicatorShape,
                      color: indicatorColor,
                    ),
                  ),
                ),
              Row(
                children: [
                  const SizedBox(width: 16),
                  IconTheme.merge(
                    data: IconThemeData(size: 24, color: foreground),
                    child: selected && selectedIcon != null
                        ? selectedIcon!
                        : icon,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DefaultTextStyle(
                      style: labelStyle,
                      child: label,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
