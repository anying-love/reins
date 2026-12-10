/// 与 OpenAI 兼容服务端点相关的连接配置。
///
/// 配置全部由外部注入，服务层不持有任何硬编码的地址、密钥或模型名。
class ApiConfig {
  /// 规范化后的 API 根地址，例如 `https://api.example.com/v1`。
  final String baseUrl;

  /// 作为 `Authorization: Bearer <apiKey>` 发送的密钥。
  final String apiKey;

  /// 单次请求的超时时间。
  final Duration timeout;

  const ApiConfig({
    required this.baseUrl,
    required this.apiKey,
    this.timeout = const Duration(seconds: 60),
  });

  /// 用于日志与错误提示的脱敏描述，不包含密钥。
  @override
  String toString() => 'ApiConfig(baseUrl: $baseUrl, apiKey: ***, timeout: $timeout)';
}
