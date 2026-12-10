import 'package:url_launcher/url_launcher_string.dart';

/// 允许被打开的外部链接协议白名单。
///
/// 只放行 http/https：`file://`、`intent://` 等协议可以拉起本机任意应用
/// 或访问本地文件，属于不应由"模型输出"直接触发的行为。
const Set<String> kAllowedExternalSchemes = {'http', 'https'};

/// 打开一个外部链接。
///
/// 链接来源可能是模型输出（间接不可信输入），
/// 因此必须先校验协议，只放行 http/https；其余一律忽略。
///
/// @return 是否真的发起了打开动作
Future<bool> openExternalUrl(String? rawUrl) async {
  if (rawUrl == null || rawUrl.isEmpty) {
    return false;
  }

  final uri = Uri.tryParse(rawUrl);
  if (uri == null ||
      !kAllowedExternalSchemes.contains(uri.scheme.toLowerCase()) ||
      uri.host.isEmpty) {
    return false;
  }

  try {
    return await launchUrlString(uri.toString());
  } catch (_) {
    // A missing handler or a platform failure must not crash the chat view.
    return false;
  }
}
