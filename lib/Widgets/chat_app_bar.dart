import 'package:flutter/material.dart';

import 'package:reins/Constants/constants.dart';
import 'package:provider/provider.dart';
import 'package:reins/Providers/chat_provider.dart';
import 'package:responsive_framework/responsive_framework.dart';

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);

    return AppBar(
      title: Column(
        children: [
          Text(
            AppConstants.appName,
            style: const TextStyle(fontFamily: AppConstants.pacificoFont),
          ),
          if (chatProvider.currentChat != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                chatProvider.currentChat!.model,
                style: const TextStyle(
                  fontFamily: AppConstants.kodeMonoFont,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
      forceMaterialTransparency: !ResponsiveBreakpoints.of(context).isMobile,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
