import 'dart:async';

import 'package:hive/hive.dart';

import 'package:reins/Constants/constants.dart';
import 'package:reins/Models/api_config.dart';
import 'package:reins/Utils/api_base_url.dart';

/// Reads the API configuration from the settings box.
///
/// This is the single place that turns the stored values into an [ApiConfig],
/// so that every consumer works with the same normalized root address and the
/// version segment never appears twice.
class ApiConfigReader {
  ApiConfigReader._();

  /// The timeout applied to every request.
  static const Duration defaultTimeout = Duration(seconds: 60);

  /// Reads the configuration from the given settings box.
  ///
  /// A stored address that cannot be used — a plaintext `http://` one or a
  /// malformed one — counts as no configuration at all, so it never reaches a
  /// request.
  static ApiConfig read(Box<dynamic> box) {
    final rawBaseUrl = box.get(SettingsKeys.apiBaseUrl) as String? ?? '';
    final apiKey = box.get(SettingsKeys.apiKey) as String? ?? '';

    return ApiConfig(
      baseUrl: ApiBaseUrl.normalize(rawBaseUrl) ?? '',
      apiKey: apiKey,
      timeout: defaultTimeout,
    );
  }

  /// Drops a stored address that must not be used.
  ///
  /// Only a version that allowed plaintext http could have written such a
  /// value. Keeping it would mean the key keeps travelling in the clear, so
  /// the address is removed and the user enters an https:// one again.
  static void purgeUnusableAddress(Box<dynamic> box) {
    final rawBaseUrl = box.get(SettingsKeys.apiBaseUrl) as String? ?? '';
    if (rawBaseUrl.isEmpty) return;
    if (ApiBaseUrl.normalize(rawBaseUrl) != null) return;

    unawaited(box.delete(SettingsKeys.apiBaseUrl));
  }
}
