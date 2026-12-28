import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import 'package:tdesign_flutter_example/documentation_quick_start.dart';

import '../../demo_page_test_utils.dart';
import 'guide_fixture.dart';

void main() {
  setUpAll(() => loadDemoGoldenFonts(guideSpec));
  setUpAll(loadGuideFonts);

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('custom theme guide ${mode.name} whole page golden', (
      tester,
    ) async {
      await pumpFullDemoPage(tester, guideSpec, mode);
      await _expectGuideGolden(tester, 'custom_theme_initial_${mode.name}.png');
      await disposeDemoPage(tester);
    }, tags: 'golden');
  }
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('custom theme guide default ${mode.name} switch golden', (
      tester,
    ) async {
      await pumpFullDemoPage(tester, guideSpec, mode);
      await tester.tap(find.text('默认主题'));
      await tester.pumpAndSettle();
      await _expectGuideGolden(tester, 'custom_theme_default_${mode.name}.png');
      await disposeDemoPage(tester);
    }, tags: 'golden');
  }
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final clicked in [false, true]) {
      testWidgets(
        'quick start preview ${mode.name} ${clicked ? 'clicked' : 'initial'} golden',
        (tester) async {
          tester.view.physicalSize = const Size(375, 600);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.runAsync(() => loadDemoGoldenFonts(guideSpec));
          final tokens = TThemeData.defaultData();
          await tester.pumpWidget(
            RepaintBoundary(
              key: const ValueKey('quick-start-preview'),
              child: MaterialApp(
                theme: guideGoldenTheme(
                  mode == ThemeMode.dark
                      ? TThemeBuilder.dark(tokens)
                      : TThemeBuilder.light(tokens),
                ),
                home: const CounterPage(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          if (clicked) {
            await tester.tap(find.text('点击次数：0'));
            await tester.pumpAndSettle();
          }
          await _expectGuideGolden(
            tester,
            'quick_start_${mode.name}_${clicked ? 'clicked' : 'initial'}.png',
            boundaryKey: 'quick-start-preview',
          );
        },
        tags: 'golden',
      );
    }
  }
  for (final followSystem in [false, true]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        'custom theme guide ${followSystem ? 'system' : 'manual'} ${mode.name} switch golden',
        (tester) async {
          final isDark = mode == ThemeMode.dark;
          tester.platformDispatcher.platformBrightnessTestValue = isDark
              ? Brightness.dark
              : Brightness.light;
          addTearDown(
            tester.platformDispatcher.clearPlatformBrightnessTestValue,
          );
          await pumpFullDemoPage(
            tester,
            guideSpec,
            isDark ? ThemeMode.light : ThemeMode.dark,
          );
          await tester.tap(
            find.text(
              followSystem
                  ? '跟随系统'
                  : isDark
                  ? '深色'
                  : '浅色',
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('当前外观：${isDark ? '深色' : '浅色'}'), findsNWidgets(2));
          expect(
            find.text('brandColor：#${isDark ? '56C08D' : '16875D'}'),
            findsNWidgets(2),
          );
          expect(find.textContaining('单元测试'), findsNothing);
          await _expectGuideGolden(
            tester,
            'custom_theme_${followSystem ? 'system' : 'manual'}_${mode.name}.png',
          );
          await disposeDemoPage(tester);
        },
        tags: 'golden',
      );
    }
  }
}

Future<void> _expectGuideGolden(
  WidgetTester tester,
  String name, {
  String boundaryKey = 'custom-theme-demo-page',
}) async {
  final target = find.byKey(ValueKey(boundaryKey));
  final golden = File('test/infrastructure/guides/goldens/$name');
  if (!golden.existsSync()) {
    // 首次 Linux 验收保留实际图供核对，缺失基线仍然报错，不自动批准。
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(target);
      final image = await boundary.toImage();
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final actual = File(
          'test/infrastructure/guides/failures/${name.replaceAll('.png', '')}_actual.png',
        );
        await actual.parent.create(recursive: true);
        await actual.writeAsBytes(
          data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
      } finally {
        image.dispose();
      }
    });
  }
  await expectLater(target, matchesGoldenFile('goldens/$name'));
}
