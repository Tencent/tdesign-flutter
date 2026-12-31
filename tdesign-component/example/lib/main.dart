import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
// The example forwards package logs to its own log printer.
// ignore: implementation_imports
import 'package:tdesign_flutter/src/util/log.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import 'base/example_route.dart';
import 'base/intl_resource_delegate.dart';
import 'config.dart';
import 'home.dart';
import 'l10n/app_localizations.dart';
import 'provider/locale_provider.dart';
import 'provider/theme_mode_provider.dart';
import 'util/web_theme_listener.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 禁止横屏
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  Log.setCustomLogPrinter(
    (level, tag, msg) => debugPrintSynchronously('[$level] $tag ==> $msg'),
  );
  exampleMap.forEach((key, value) {
    for (var model in value) {
      examplePageList.add(model);
    }
  });
  sideBarExamplePage.forEach(examplePageList.add);
  TExampleRoute.init();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late TThemeData _themeData;
  late final ThemeModeProvider _themeModeProvider;
  VoidCallback? _stopWebThemeListener;

  @override
  void initState() {
    super.initState();
    _themeData = TThemeData.defaultData();
    _themeModeProvider = ThemeModeProvider();
    WidgetsBinding.instance.addPostFrameCallback(_initializeTheme);
    debugPrintSynchronously(
      '_darkThemeData.bgColorPage： ${_themeData.bgColorPage}，_themeData.dark?.bgColorPage: ${_themeData.dark?.bgColorPage}',
    );
  }

  @override
  void dispose() {
    _stopWebThemeListener?.call();
    _themeModeProvider.dispose();
    super.dispose();
  }

  void _initializeTheme(Duration _) async {
    if (!mounted) {
      return;
    }
    _stopWebThemeListener = listenToWebThemeUpdates(onUpdate: _applyWebTheme);
    if (_themeModeProvider.themeMode == ThemeMode.system) {
      await _themeModeProvider.initThemeMode();
    }
  }

  void _applyWebTheme(TThemeData themeData, ThemeMode? mode) {
    if (!mounted) {
      return;
    }
    if (mode != null) {
      _themeModeProvider.themeMode = mode;
    }
    setState(() => _themeData = themeData);
  }

  @override
  Widget build(BuildContext context) {
    var delegate = IntlResourceDelegate(context);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _themeModeProvider),
        ChangeNotifierProvider(
          create: (_) {
            final provider = LocaleProvider();
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              await provider.initLocale();
            });
            return provider;
          },
        ),
      ],
      child: Consumer2<ThemeModeProvider, LocaleProvider>(
        builder: (context, themeModeProvider, localeProvider, child) {
          return MaterialApp(
            title: 'TDesign Flutter Example',
            theme: TThemeBuilder.light(_themeData),
            darkTheme: TThemeBuilder.dark(_themeData),
            themeMode: themeModeProvider.themeMode,
            home: PlatformUtil.isWeb
                ? null
                : Builder(
                    builder: (context) {
                      // 设置文案代理,国际化需要在MaterialApp初始化完成之后才生效,而且需要每次更新context
                      setTResourceBuilder(
                        (context) => delegate..updateContext(context),
                        needAlwaysBuild: true,
                      );
                      return MyHomePage(
                        title: AppLocalizations.of(context)?.components ?? '',
                        onThemeChange: (themeData) {
                          setState(() {
                            _themeData = themeData;
                          });
                        },
                      );
                    },
                  ),
            // 设置国际化处理
            locale: localeProvider.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            onGenerateRoute: TExampleRoute.onGenerateRoute,
            routes: _getRoutes(delegate),
          );
        },
      ),
    );
  }

  Map<String, WidgetBuilder> _getRoutes(IntlResourceDelegate delegate) {
    if (PlatformUtil.isWeb) {
      return {
        for (var model in examplePageList)
          model.name: (context) => model.pageBuilder.call(context, model),
      }..putIfAbsent('/', () {
        // Web 模式下通过路由创建 MyHomePage，需要传入 onThemeChange 回调
        // 并设置文案代理（与非 Web 模式保持一致）
        return (context) => Builder(
          builder: (context) {
            setTResourceBuilder(
              (context) => delegate..updateContext(context),
              needAlwaysBuild: true,
            );
            return MyHomePage(
              title:
                  AppLocalizations.of(context)?.components ??
                  'TDesign Flutter 组件库',
              onThemeChange: (themeData) {
                setState(() {
                  _themeData = themeData;
                });
              },
            );
          },
        );
      });
    } else {
      return const {};
    }
  }
}
