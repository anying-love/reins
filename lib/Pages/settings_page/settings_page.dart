import 'package:flutter/material.dart';

import 'package:reins/Constants/constants.dart';
import 'package:reins/l10n/app_localizations.dart';

import 'subwidgets/subwidgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.appSettings,
          style: const TextStyle(fontFamily: AppConstants.pacificoFont),
        ),
      ),
      body: SafeArea(child: const _SettingsPageContent()),
    );
  }
}

class _SettingsPageContent extends StatelessWidget {
  const _SettingsPageContent();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        ThemesSettings(),
        const SizedBox(height: 16),
        LanguageSettings(),
        const SizedBox(height: 16),
        ApiSettings(),
      ],
    );
  }
}
