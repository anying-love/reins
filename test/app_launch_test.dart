import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:reins/Constants/constants.dart';
import 'package:reins/Models/chat_message.dart';
import 'package:reins/Pages/chat_page/subwidgets/chat_bubble/chat_bubble.dart';
import 'package:reins/Pages/chat_page/subwidgets/chat_text_field.dart';
import 'package:reins/Pages/main_page.dart';
import 'package:reins/Pages/settings_page/settings_page.dart';
import 'package:reins/Pages/settings_page/subwidgets/api_settings.dart';
import 'package:reins/Services/services.dart';
import 'package:reins/Utils/material_color_adapter.dart';
import 'package:reins/l10n/app_localizations.dart';
import 'package:reins/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Guards the launch path of the application.
///
/// The tree that [main] installs is built by [buildReinsApp], so this test
/// exercises the real startup sequence. A failure in that sequence (a missing
/// localization key, a provider that throws while it is created, a lookup
/// for a provider that is not registered) fails the test instead of leaving
/// the user with an application that never appears.
/// The file this file works with.
///
/// Every test file that touches a database needs a file of its own, because
/// the test runner runs the files at the same time.
const String _databaseFileName = 'launch_test.db';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory hiveDirectory;

  setUp(() async {
    PathProviderPlatform.instance = _TempPathProviderPlatform();

    await PathManager.initialize();

    hiveDirectory = await Directory.systemTemp.createTemp('reins_launch_test');
    Hive.init(hiveDirectory.path);

    // The adapter registry is global, so it may only be registered once.
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(MaterialColorAdapter());
    }

    await Hive.openBox('settings');
  });

  tearDown(() async {
    await Hive.close();

    if (hiveDirectory.existsSync()) {
      await hiveDirectory.delete(recursive: true);
    }
  });

  testWidgets('the application builds its first frame', (tester) async {
    await tester.pumpWidget(
      buildReinsApp(
        Hive.box('settings'),
        databaseService: DatabaseService(fileName: _databaseFileName),
      ),
    );

    // The first frame plus the asynchronous start-up work of the providers.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(tester.takeException(), isNull);
    expect(find.byType(MaterialApp), findsOneWidget);

    // The new composer replaces the old centered welcome/configuration UI.
    expect(find.byType(ChatTextField), findsOneWidget);
  });

  testWidgets('the settings page opens', (tester) async {
    await tester.pumpWidget(
      buildReinsApp(
        Hive.box('settings'),
        databaseService: DatabaseService(fileName: _databaseFileName),
      ),
    );

    final navigatorContext = tester.element(find.byType(ReinsMainPage));
    unawaited(Navigator.of(navigatorContext).pushNamed('/settings'));

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets('the settings page does not repeat the model selection', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ApiSettings()),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(ApiSettings), findsOneWidget);

    // The model is chosen on the main screen, so this block holds only the
    // endpoint address and the key.
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.byType(DropdownButton<String>), findsNothing);
  });

  testWidgets('a plaintext address is refused with its own message', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ApiSettings()),
      ),
    );
    await tester.pump();

    final l10n = AppLocalizations.of(tester.element(find.byType(ApiSettings)));

    await tester.enterText(
      find.byType(TextField).first,
      'http://api.example.com/v1',
    );
    await tester.pump();

    await tester.tap(find.text(l10n.apiTestConnection));
    await tester.pump();

    expect(tester.takeException(), isNull);

    // The address is refused before anything is sent, and the reason says
    // that the transport has to be encrypted.
    expect(find.text(l10n.apiAddressHttpsRequired), findsOneWidget);
    expect(find.text(l10n.apiAddressInvalid), findsNothing);
  });

  testWidgets('a markdown answer is rendered', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ChatBubble(
            message: ChatMessage(
              '# Heading\n\nSome **bold** text.\n\n<think>reasoning</think>',
              role: ChatMessageRole.assistant,
            ),
          ),
        ),
      ),
    );

    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Heading'), findsOneWidget);
    expect(find.textContaining('bold'), findsOneWidget);
  });

  test('the chat database is created on launch', () async {
    final databasePath = path.join(await getDatabasesPath(), _databaseFileName);

    final service = DatabaseService(fileName: _databaseFileName);
    await service.open(_databaseFileName);

    expect(File(databasePath).existsSync(), isTrue);

    await service.close();
    await databaseFactoryFfi.deleteDatabase(databasePath);
  });
}

class _TempPathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return Directory.systemTemp.path;
  }
}
