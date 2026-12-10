import 'package:flutter/widgets.dart';
import 'package:hive/hive.dart';

/// 应用语言设置。
///
/// 语言选择保存在 Hive 的 `settings` box 中，键为 [settingKey]。
/// 值为 null 时表示"跟随系统"。
class AppLocale {
  /// Hive `settings` box 中保存语言代码的键。
  static const String settingKey = 'locale';

  /// 应用内置支持的语言代码（顺序即设置界面中的显示顺序）。
  static const List<String> supportedLanguageCodes = [
    'en',
    'zh',
    'fr',
    'pt',
    'id',
    'tr',
  ];

  /// 从设置中读取语言；未设置时返回 null 表示跟随系统。
  static Locale? fromSettings(Box<dynamic> box) {
    final code = box.get(settingKey) as String?;
    if (code == null || !supportedLanguageCodes.contains(code)) {
      return null;
    }
    return Locale(code);
  }

  /// 写入语言选择；传入 null 表示跟随系统。
  static Future<void> saveSettings(Box<dynamic> box, String? code) async {
    if (code == null) {
      await box.delete(settingKey);
      return;
    }
    await box.put(settingKey, code);
  }
}
