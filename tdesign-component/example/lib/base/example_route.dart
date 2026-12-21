import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../config.dart';
import '../documentation_quick_start.dart';
import '../documentation_theme_demo.dart';
import '../setting.dart';
import 'api_widget.dart';
import 'example_base.dart';

class TExampleRoute {
  static final Map<String, ExamplePageModel> pageModelList = {};
  static const String aboutPath = 'about';
  static const String apiPath = 'api';

  static String getApiPath(ExamplePageModel? model) {
    return '$apiPath?${model?.name}';
  }

  static void init() {
    exampleMap.forEach((key, value) {
      for (var model in value) {
        pageModelList[model.name] = model;
      }
    });
    pageModelList['getting-started'] = ExamplePageModel(
      text: '快速开始',
      name: 'getting-started',
      pageBuilder: (_, _) => const CounterPage(),
    );
    pageModelList['custom-theme'] = ExamplePageModel(
      text: '自定义主题',
      name: 'custom-theme',
      pageBuilder: (_, _) => const DocumentationThemeGuidePage(),
    );
    // 指南运行效果使用独立路由，不加入组件清单或 API 生成。
    for (final scene in DocumentationThemeScene.values) {
      final name = 'custom-theme-${scene.name}';
      pageModelList[name] = ExamplePageModel(
        text: '自定义主题',
        name: name,
        pageBuilder: (_, _) => DocumentationThemeDemo(scene: scene),
      );
    }
    // 添加关于页路由
    pageModelList[aboutPath] = ExamplePageModel(
      text: '设置',
      name: 'settingPage',
      pageBuilder: (context, model) => const SettingPage(),
    );
  }

  static void add(ExamplePageModel model) {
    pageModelList[model.name] = model;
  }

  /// 归一化路由名：去掉 `-` 并转小写，用于兜底匹配站点 kebab-case 路径与
  /// Flutter camelCase 注册名（如 `swipe-cell` ↔ `swipeCell`）。
  static String _normalize(String name) =>
      name.replaceAll('-', '').toLowerCase();

  static ExamplePageModel? _modelFor(String name) =>
      pageModelList[name] ??
      pageModelList.entries
          .where((entry) => _normalize(entry.key) == _normalize(name))
          .map((entry) => entry.value)
          .firstOrNull;

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final url = settings.name ?? 'unknown';
    var strings = url.split('?');
    var name = strings[0];
    final model = _modelFor(name);
    var paramsMap = <String, String>{};
    if (strings.length > 1) {
      var params = strings[1].split('&');
      for (var element in params) {
        var kv = element.split('=');
        var key = kv[0];
        var value = '';
        if (kv.length > 1) {
          value = kv[1];
        }
        paramsMap[key] = value;
      }
    }
    if (model != null) {
      if (paramsMap['showAction'] == '1') {
        model.showAction = true;
      }
      final Route route = MaterialPageRoute(
        settings: settings,
        builder: (context) => model.pageBuilder(context, model),
      );
      return route;
    } else {
      if (name.startsWith(apiPath)) {
        if (strings.length > 1) {
          var component = strings[1];
          final Route route = MaterialPageRoute(
            settings: settings,
            builder: (context) => ApiPage(model: _modelFor(component)),
          );
          return route;
        }
      }
      return MaterialPageRoute(
        settings: settings,
        builder: (context) => Center(child: Text('error, url:$url')),
      );
    }
  }
}
