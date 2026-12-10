import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;

import 'package:reins/Constants/constants.dart';

/// Reads and writes the stored image attachments.
///
/// The attachments are persisted as a JSON list of paths relative to the
/// application documents directory, so that the absolute path of a device
/// stays out of the database.
class StoredImages {
  StoredImages._();

  /// Resolves the stored paths into files.
  ///
  /// Returns `null` when the payload is missing or cannot be parsed, so that
  /// a corrupted entry never prevents a message or a cleanup job from being
  /// processed.
  static List<File>? resolve(String? raw) {
    if (raw == null) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;

      return decoded.map((imageRelativePath) {
        return File(path.join(
          PathManager.instance.documentsDirectory.path,
          imageRelativePath.toString(),
        ));
      }).toList();
    } catch (_) {
      return null;
    }
  }

  /// Converts the files into the stored representation.
  ///
  /// Returns `null` when there are no attachments.
  static String? store(List<File>? images) {
    if (images == null) return null;

    final relativePathImages = images.map((file) {
      return path.relative(
        file.path,
        from: PathManager.instance.documentsDirectory.path,
      );
    }).toList();

    return jsonEncode(relativePathImages);
  }
}
