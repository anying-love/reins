// Hive writes are fire-and-forget in these synchronous test bodies.
// ignore_for_file: discarded_futures

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as path;

import 'package:reins/Constants/constants.dart';
import 'package:reins/Utils/api_config_reader.dart';

void main() {
  // A dedicated directory, so that this file does not fight over the same
  // Hive box as the other tests that run in parallel.
  final hivePath = path.join(
    Directory.current.path,
    'test',
    'assets',
    'api_config_reader_test',
  );

  late Box<dynamic> box;

  setUpAll(() async {
    Directory(hivePath).createSync(recursive: true);

    Hive.init(hivePath);
    await Hive.openBox('settings');
  });

  setUp(() async {
    box = Hive.box('settings');
    await box.clear();
  });

  tearDownAll(() async {
    await Hive.close();
  });

  group('ApiConfigReader.read', () {
    test('normalizes a stored https address', () {
      box.put(SettingsKeys.apiBaseUrl, 'https://api.example.com');
      box.put(SettingsKeys.apiKey, 'sk-test');

      final config = ApiConfigReader.read(box);

      expect(config.baseUrl, 'https://api.example.com/v1');
      expect(config.apiKey, 'sk-test');
    });

    test('a stored plaintext address counts as no configuration', () {
      box.put(SettingsKeys.apiBaseUrl, 'http://api.example.com/v1');

      final config = ApiConfigReader.read(box);

      expect(config.baseUrl, isEmpty);
    });

    test('a malformed address counts as no configuration', () {
      box.put(SettingsKeys.apiBaseUrl, 'api.example.com');

      final config = ApiConfigReader.read(box);

      expect(config.baseUrl, isEmpty);
    });
  });

  group('ApiConfigReader.purgeUnusableAddress', () {
    test('removes a stored plaintext address', () {
      box.put(SettingsKeys.apiBaseUrl, 'http://api.example.com/v1');
      box.put(SettingsKeys.apiKey, 'sk-test');

      ApiConfigReader.purgeUnusableAddress(box);

      expect(box.get(SettingsKeys.apiBaseUrl), isNull);

      // The key survives, so only the address has to be entered again.
      expect(box.get(SettingsKeys.apiKey), 'sk-test');
    });

    test('keeps a usable address', () {
      box.put(SettingsKeys.apiBaseUrl, 'https://api.example.com/v1');

      ApiConfigReader.purgeUnusableAddress(box);

      expect(box.get(SettingsKeys.apiBaseUrl), 'https://api.example.com/v1');
    });

    test('does nothing when no address is stored', () {
      ApiConfigReader.purgeUnusableAddress(box);

      expect(box.get(SettingsKeys.apiBaseUrl), isNull);
    });
  });
}
