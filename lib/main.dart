import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:reins/Constants/constants.dart';
import 'package:reins/Pages/chat_page/chat_page_view_model.dart';
import 'package:reins/Pages/main_page.dart';
import 'package:reins/Pages/settings_page/settings_page.dart';
import 'package:reins/Providers/chat_provider.dart';
import 'package:reins/Services/services.dart';
import 'package:reins/Utils/api_config_reader.dart';
import 'package:reins/Utils/app_locale.dart';
import 'package:reins/Utils/material_color_adapter.dart';
import 'package:reins/Utils/request_review_helper.dart';
import 'package:reins/l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // 文档目录只解析一次：Hive 与图片存储共用同一个目录，
  // 避免启动路径上重复调用 path_provider 插件。
  await PathManager.initialize();

  Hive.init(PathManager.instance.documentsDirectory.path);

  Hive.registerAdapter(MaterialColorAdapter());

  await Hive.openBox('settings');

  final settingsBox = Hive.box('settings');

  runApp(buildReinsApp(settingsBox));

  // 评分提示与首帧无关：如果在 runApp 之前 await 原生的评分弹窗，
  // 弹窗关闭前应用一直停在启动画面（白屏 + 启动图），这是启动缓慢的主因。
  // 因此放到首帧渲染完成之后再触发，并且不阻塞任何后续逻辑。
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(_maybeRequestReview());
  });
}

/// The provider tree the application runs on.
///
/// It lives in a function of its own so that the launch path can be exercised
/// by a test without copying it: a copied tree drifts away from the one the
/// application actually uses, and the drift is invisible until the app fails
/// to start.
///
/// The [databaseService] is the database the tree works with. The
/// application uses the production one; a test that runs next to the
/// production code passes a database of its own, so that the two do not
/// fight over the same file.
Widget buildReinsApp(
  Box<dynamic> settingsBox, {
  DatabaseService? databaseService,
}) {
  return MultiProvider(
    providers: [
      Provider<OpenAiService>(
        create: (_) => OpenAiService(config: ApiConfigReader.read(settingsBox)),
        dispose: (_, value) => value.dispose(),
      ),
      Provider(create: (_) => databaseService ?? DatabaseService()),
      Provider(create: (_) => PermissionService()),
      Provider(create: (_) => ImageService()),
      ChangeNotifierProvider(
        create: (context) => ChatProvider(
          // Read by the type the provider was registered with: `provider`
          // resolves an inherited scope by its exact type, so asking for the
          // `ModelClient` supertype would not find the `OpenAiService`
          // instance and the lookup would fail while the first frame is
          // built.
          client: context.read<OpenAiService>(),
          databaseService: context.read(),
        ),
      ),
      ChangeNotifierProvider(
        create: (context) => ChatPageViewModel(
          chatProvider: context.read(),
          permissionService: context.read(),
          imageService: context.read(),
        ),
      ),
    ],
    child: const ReinsApp(),
  );
}

/// 尝试弹出应用内评分提示。任何失败都不影响正常使用。
Future<void> _maybeRequestReview() async {
  try {
    final reviewHelper = await RequestReviewHelper.initialize();
    await reviewHelper.incrementCount();

    if (!await reviewHelper.shouldRequestReview()) return;

    final inAppReview = InAppReview.instance;
    if (await inAppReview.isAvailable()) {
      await inAppReview.requestReview();
    }
  } catch (_) {
    // 评分功能失败可以安全忽略。
  }
}

class ReinsApp extends StatelessWidget {
  const ReinsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box('settings').listenable(
        keys: ['color', 'brightness', AppLocale.settingKey],
      ),
      builder: (context, box, _) {
        return MaterialApp(
          title: AppConstants.appName,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              brightness: _brightness ?? MediaQuery.platformBrightnessOf(context),
              dynamicSchemeVariant: DynamicSchemeVariant.neutral,
              seedColor: box.get('color', defaultValue: Colors.grey),
            ),
            appBarTheme: const AppBarTheme(centerTitle: true),
            useMaterial3: true,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: AppLocale.fromSettings(box),
          builder: (context, child) => ResponsiveBreakpoints.builder(
            breakpoints: [
              const Breakpoint(start: 0, end: 450, name: MOBILE),
              const Breakpoint(start: 451, end: 800, name: TABLET),
              const Breakpoint(start: 801, end: 1920, name: DESKTOP),
            ],
            useShortestSide: true,
            child: child!,
          ),
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case '/':
                return MaterialPageRoute(
                  builder: (context) => const ReinsMainPage(),
                );
              case '/settings':
                return MaterialPageRoute(
                  builder: (context) => const SettingsPage(),
                );
              default:
                // 未实现的路由返回 404 页面，而不是在 release 下断言失败后返回 null
                // （null 路由会直接让 Navigator 抛异常）。
                return MaterialPageRoute(
                  builder: (context) => _NotFoundPage(routeName: settings.name),
                );
            }
          },
        );
      },
    );
  }

  Brightness? get _brightness {
    final brightnessValue = Hive.box('settings').get('brightness');
    if (brightnessValue == null) return null;
    return brightnessValue == 1 ? Brightness.light : Brightness.dark;
  }
}

/// 兜底的 404 页面。
class _NotFoundPage extends StatelessWidget {
  final String? routeName;

  const _NotFoundPage({this.routeName});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appSettings)),
      body: Center(
        child: Text('${l10n.errorGeneric}\n$routeName'),
      ),
    );
  }
}
