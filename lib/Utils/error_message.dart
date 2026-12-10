import 'package:reins/Models/api_exception.dart';
import 'package:reins/l10n/app_localizations.dart';

/// Resolves an [ApiException] into the active language.
///
/// The service layer only carries a stable identifier ([ApiErrorKey] or
/// [ApiException.statusCode]); the actual wording is resolved here so it can be
/// localized.
String localizedErrorMessage(AppLocalizations l10n, ApiException error) {
  return _withServerMessage(_baseMessage(l10n, error), error.serverMessage);
}

/// The localized wording of an error, without the reason the server gave.
String _baseMessage(AppLocalizations l10n, ApiException error) {
  final errorKey = error.errorKey;
  if (errorKey != null) {
    // 穷尽的 switch：新增一种 ApiErrorKey 而这里没有处理时，编译器会报错。
    return switch (errorKey) {
      ApiErrorKey.modelsUnsupported => l10n.modelDiscoveryUnsupported,
      ApiErrorKey.timeout => l10n.errorTimeout,
      ApiErrorKey.network => l10n.errorNetworkUnreachable,
      ApiErrorKey.networkLost => l10n.errorNetworkLost,
      ApiErrorKey.tls => l10n.errorTls,
      ApiErrorKey.invalidResponse => l10n.errorInvalidResponse,
      ApiErrorKey.generic => l10n.errorGeneric,
      ApiErrorKey.chatNotFound => l10n.errorChatNotFound,
    };
  }

  final statusCode = error.statusCode;
  if (statusCode != null) {
    return _httpErrorMessage(l10n, statusCode);
  }

  return l10n.errorGeneric;
}

/// Appends the reason the server gave, when there is one.
///
/// 服务端说明了原因（模型不存在、参数不被接受……）时，把它显示出来，
/// 用户才能知道该改地址、改密钥还是改模型。
String _withServerMessage(String message, String? serverMessage) {
  if (serverMessage == null || serverMessage.isEmpty) return message;

  return '$message\n$serverMessage';
}

/// Resolves an HTTP status code into a localized message.
///
/// 注意：**不会**回显服务端响应体。
/// 只有结构化错误对象里的 `message` 会被取出（见 `OpenAiService`），
/// 其余内容完全由服务端控制，原样显示会让被投毒或恶意的服务端
/// 得以在 App 界面上注入任意文本（内容伪装 / 钓鱼文案）。
String _httpErrorMessage(AppLocalizations l10n, int statusCode) {
  final reason = switch (statusCode) {
    400 => l10n.httpError400,
    401 => l10n.httpError401,
    403 => l10n.httpError403,
    404 => l10n.httpError404,
    408 => l10n.httpError408,
    429 => l10n.httpError429,
    500 => l10n.httpError500,
    502 => l10n.httpError502,
    503 => l10n.httpError503,
    504 => l10n.httpError504,
    _ => l10n.httpErrorOther,
  };

  return '$reason\n(HTTP $statusCode)';
}
