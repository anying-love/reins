import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// 应用数据目录的解析与缓存。
///
/// 目录只解析一次并缓存，避免在启动路径上重复调用 path_provider 插件。
class PathManager {
  static final PathManager _instance = PathManager._internal();

  Directory? _documentsDirectory;

  PathManager._internal();

  /// 解析应用文档目录。
  ///
  /// Linux 上使用应用支持目录（与 Hive 的存放位置一致），
  /// 其余平台使用应用文档目录。
  static Future<Directory> _resolveDocumentsDirectory() async {
    if (Platform.isLinux) {
      return getApplicationSupportDirectory();
    }
    return getApplicationDocumentsDirectory();
  }

  /// 解析并缓存应用文档目录。
  static Future<void> initialize() async {
    _instance._documentsDirectory = await _resolveDocumentsDirectory();
  }

  /// 已解析的应用文档目录。
  ///
  /// 必须在 [initialize] 之后使用，否则会抛出 [StateError]。
  Directory get documentsDirectory {
    final directory = _documentsDirectory;
    if (directory == null) {
      throw StateError('PathManager 尚未初始化。');
    }
    return directory;
  }

  static PathManager get instance => _instance;
}
