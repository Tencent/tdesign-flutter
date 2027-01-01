import 'dart:io';

import 'package:flutter/services.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import 'package:tdesign_flutter_example/documentation_theme_demo.dart';

import '../../demo_page_test_utils.dart';

const guideSpec = DemoPageTestSpec(
  name: 'custom-theme',
  title: '自定义主题',
  page: DocumentationThemeGuidePage(themeAdapter: guideGoldenTheme),
  expectedTexts: ['JSON 配置', '组件局部样式', '明暗模式'],
  goldenDirectory: 'infrastructure/guides',
);

Future<void> loadGuideFonts() async {
  final flutterBin = File(Platform.resolvedExecutable)
      .parent
      .parent
      .parent
      .parent
      .parent;
  await (FontLoader('monospace')..addFont(
        File(
          '${flutterBin.path}/cache/artifacts/material_fonts/Roboto-Regular.ttf',
        ).readAsBytes().then(ByteData.sublistView),
      ))
      .load();
  // 指南内部 MaterialApp 使用默认字体栈；为其中文 fallback 加载测试字体。
  await (FontLoader('Microsoft YaHei')..addFont(
        File('test/fonts/TDesignGoldenCJK-Regular.otf')
            .readAsBytes()
            .then(ByteData.sublistView),
      ))
      .load();
}

ThemeData guideGoldenTheme(ThemeData theme) {
  const fallback = ['Roboto', 'TDesign Golden CJK'];
  return theme.copyWith(
    textTheme: theme.textTheme.apply(
      fontFamily: 'Roboto',
      fontFamilyFallback: fallback,
    ),
    primaryTextTheme: theme.primaryTextTheme.apply(
      fontFamily: 'Roboto',
      fontFamilyFallback: fallback,
    ),
  );
}
