/// 应用内可展示的错误标识。
///
/// 用枚举而不是字符串：新增一种错误时，任何没有处理它的 `switch`
/// 都会编译失败，而不是在运行时悄悄落到默认分支。
enum ApiErrorKey {
  /// 端点不支持模型发现（404/405）。
  modelsUnsupported,

  /// 请求超时。
  timeout,

  /// 网络不可达。
  network,

  /// 流式过程中连接中断。
  networkLost,

  /// TLS 握手失败。
  tls,

  /// 响应无法解析。
  invalidResponse,

  /// 未归类的错误。
  generic,

  /// 目标会话已不存在。
  chatNotFound,
}

/// 应用内可展示的错误。
///
/// 异常只携带稳定的标识（[statusCode] 与 [errorKey]），
/// 展示层用 `AppLocalizations` 解析成当前语言的文案，
/// 服务层因此不需要持有任何面向用户的文案。
class ApiException implements Exception {
  /// 触发该错误的 HTTP 状态码（如果来自 HTTP 响应）。
  final int? statusCode;

  /// 稳定的错误标识，例如 [ApiErrorKey.networkLost]、[ApiErrorKey.generic]。
  final ApiErrorKey? errorKey;

  /// 服务端给出的原因，例如 `model not found`。
  ///
  /// 只包含从结构化错误对象里取出的一行纯文本，不含密钥，也不含任何标记。
  final String? serverMessage;

  ApiException({this.statusCode, this.errorKey, this.serverMessage});

  @override
  String toString() {
    // 刻意不包含 serverMessage：它来自服务端，可能回显了请求内容。
    return 'ApiException(statusCode: $statusCode, errorKey: ${errorKey?.name})';
  }
}
