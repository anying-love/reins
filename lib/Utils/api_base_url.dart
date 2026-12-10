/// 将用户填写的 API 地址规范化为 OpenAI 兼容接口使用的根地址。
///
/// 规范化规则：
/// - 只接受 `https`，明文 `http` 一律拒绝；
/// - 以 `/chat/completions` 或 `/completions` 结尾 → 去掉该路径；
/// - 以 `/v1` 结尾 → 原样保留；
/// - 其余情况 → 补上 `/v1`。
///
/// 因此 `https://host`、`https://host/v1` 与 `https://host/v1/chat/completions`
/// 都会得到同一个结果，`/v1` 永远只出现一次。
class ApiBaseUrl {
  ApiBaseUrl._();

  static const String _versionSegment = 'v1';

  /// 返回规范化后的根地址；输入不是可用的 https 地址时返回 `null`。
  ///
  /// 明文 `http` 被拒绝：密钥放在 `Authorization` 头里，明文传输时链路上的
  /// 任何一站都能读到它。
  ///
  /// 查询串、片段与 URL 内嵌的用户信息都会被丢弃，
  /// 以免密钥或敏感参数残留在地址里。
  static String? normalize(String? input) {
    final trimmed = input?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;

    // >>> TEMP-LAN-HTTP 临时局域网支持：开始（整块删除即完全恢复原有“仅 https”行为）
    // 放行局域网内自建 OpenAI 兼容服务（如 llama.cpp 的 llama-server）的明文 http。
    // 仅当主机是私有网段/回环 IP 时放行，公网 http 与任何非 IP 主机名仍然一律拒绝。
    final bool isLanHttp = uri.scheme == 'http' && _isPrivateHost(uri.host);
    if (uri.scheme != 'https' && !isLanHttp) return null;
    // <<< TEMP-LAN-HTTP 临时局域网支持：结束

    if (uri.host.isEmpty) return null;

    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();

    // 用户经常直接粘贴完整端点，去掉结尾的补全路径。
    if (segments.length >= 2 &&
        segments[segments.length - 2] == 'chat' &&
        segments.last == 'completions') {
      segments.removeRange(segments.length - 2, segments.length);
    } else if (segments.isNotEmpty && segments.last == 'completions') {
      segments.removeLast();
    }

    // /v1 只允许出现一次。
    if (segments.isEmpty || segments.last != _versionSegment) {
      segments.add(_versionSegment);
    }

    final buffer = StringBuffer()
      ..write(uri.scheme)
      ..write('://')
      ..write(uri.host);

    if (uri.hasPort) {
      buffer
        ..write(':')
        ..write(uri.port);
    }

    for (final segment in segments) {
      buffer
        ..write('/')
        ..write(Uri.encodeComponent(segment));
    }

    return buffer.toString();
  }

  /// 地址是否使用了明文 `http` 协议。
  ///
  /// 设置页用它把「明文不安全」和「地址写错了」区分开，
  /// 好给出对应的提示而不是笼统地说地址无效。
  static bool isInsecure(String? input) {
    final trimmed = input?.trim() ?? '';
    if (trimmed.isEmpty) return false;

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;

    return uri.scheme == 'http';
  }

  /// 拼接模型列表地址：`{baseUrl}/models`。
  static Uri modelsUri(String baseUrl) => Uri.parse('${_trimTrailingSlashes(baseUrl)}/models');

  /// 拼接对话地址：`{baseUrl}/chat/completions`。
  static Uri chatCompletionsUri(String baseUrl) =>
      Uri.parse('${_trimTrailingSlashes(baseUrl)}/chat/completions');

  // >>> TEMP-LAN-HTTP 临时局域网支持：开始（与 normalize 中的标记区块成对删除）
  /// 主机是否为局域网/回环地址，只认 IPv4 字面量。
  static bool _isPrivateHost(String host) {
    final parts = host.split('.');
    if (parts.length != 4) return false;

    final octets = <int>[];
    for (final part in parts) {
      final value = int.tryParse(part);
      if (value == null || value < 0 || value > 255) return false;
      octets.add(value);
    }

    final a = octets[0];
    final b = octets[1];
    return a == 127 || // 回环 127.0.0.0/8
        a == 10 || // 10.0.0.0/8
        (a == 192 && b == 168) || // 192.168.0.0/16
        (a == 172 && b >= 16 && b <= 31) || // 172.16.0.0/12
        (a == 169 && b == 254) || // 链路本地 169.254.0.0/16
        (a == 100 && b >= 64 && b <= 127); // CGNAT 100.64.0.0/10
  }
  // <<< TEMP-LAN-HTTP 临时局域网支持：结束

  /// 去掉结尾多余的斜杠，避免拼接路径时出现 `//`。
  static String _trimTrailingSlashes(String baseUrl) {
    return baseUrl.replaceFirst(RegExp(r'/+$'), '');
  }
}
