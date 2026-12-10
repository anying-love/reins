import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import 'package:reins/Utils/app_locale.dart';
import 'package:reins/l10n/app_localizations.dart';

/// 语言选择。
///
/// 选择结果写入 Hive 的 `settings` box，MaterialApp 监听该键并即时切换语言。
class LanguageSettings extends StatelessWidget {
  const LanguageSettings({super.key});

  /// "跟随系统"使用的哨兵值（不写入设置）。
  static const String _systemValue = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final box = Hive.box('settings');
    final current = AppLocale.fromSettings(box);

    final options = <String, String>{
      _systemValue: l10n.languageSystemDefault,
      'en': l10n.languageEnglish,
      'zh': l10n.languageChinese,
      'fr': l10n.languageFrench,
      'pt': l10n.languagePortuguese,
      'id': l10n.languageIndonesian,
      'tr': l10n.languageTurkish,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.languageTitle,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        RadioGroup<String>(
          groupValue: current?.languageCode ?? _systemValue,
          onChanged: (value) async {
            if (value == null) return;
            await AppLocale.saveSettings(
              box,
              value == _systemValue ? null : value,
            );
          },
          child: Column(
            children: options.entries
                .map(
                  (entry) => RadioListTile<String>(
                    value: entry.key,
                    title: Text(entry.value),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    visualDensity: VisualDensity.compact,
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}
