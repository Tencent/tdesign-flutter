import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import 'package:tdesign_flutter_example/base/example_code_viewer.dart';
import 'package:tdesign_flutter_example/config.dart';
import 'package:tdesign_flutter_example/provider/theme_mode_provider.dart';

import 'demo_page_test_utils.dart';

void main() {
  testWidgets('所有公开分组的代码资源均已打包且非空', (tester) async {
    await tester.runAsync(() async {
      final manifest = jsonDecode(
        await rootBundle.loadString('assets/code/manifest.json'),
      ) as Map<String, dynamic>;
      final groups = manifest['groups'] as Map<String, dynamic>;
      expect(groups.length, greaterThanOrEqualTo(60));
      var count = 0;
      for (final modules in groups.values) {
        for (final module in modules as List<dynamic>) {
          for (final item in module['items'] as List<dynamic>) {
            final key = item['assetKey'];
            final code = await rootBundle.loadString('assets/code/$key.txt');
            expect(code.trim(), isNotEmpty, reason: '$key');
            count++;
          }
        }
      }
      expect(count, greaterThanOrEqualTo(370));
    });
  });

  for (final page in [
    (
      name: 'fab',
      group: 'fab',
      entries: <String, String>{
        '纯图标悬浮按钮': 'FabIconOnlyExample',
        '图标加文字悬浮按钮': 'FabIconTextExample',
        '可移动悬浮按钮': 'FabDraggableExample',
        '带自动收缩功能': 'FabCollapsibleExample',
      },
    ),
    (
      name: 'imageViewer',
      group: 'image-viewer',
      entries: <String, String>{'带操作图片预览': 'ImageViewerWithActionsExample'},
    ),
  ]) {
    testWidgets('${page.name} 工具栏直接选择并展示示例代码', (tester) async {
      await tester.runAsync(() => preloadDemoCodeGroup(page.group));
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final model = exampleMap.values
          .expand((items) => items)
          .singleWhere((model) => model.name == page.name);
      model.showAction = true;
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ThemeModeProvider(),
          child: MaterialApp(
            theme: TThemeBuilder.light(TThemeData.defaultData()),
            home: Builder(
              builder: (context) => model.pageBuilder(context, model),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final entry in page.entries.entries) {
        await tester.tap(find.byIcon(TIcons.code));
        await waitForDemoWidget(tester, find.text('选择示例代码'));
        expect(find.text('选择示例代码'), findsOneWidget);
        final option = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(entry.key),
        );
        await tester.ensureVisible(option);
        await tester.tap(option);
        await waitForDemoWidget(tester, find.byType(Markdown));
        final panel = find.byType(Markdown);
        expect(panel, findsOneWidget);
        final source = await tester.runAsync(
          () => rootBundle.loadString(
            'assets/code/${page.group}.${entry.value}.txt',
          ),
        );
        expect(source, contains('class ${entry.value}'));
        expect(tester.widget<Markdown>(panel).data, '```dart\n$source\n```');
        Navigator.of(tester.element(panel)).pop();
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('深色代码面板沿用应用卡片色和原有遮罩', (tester) async {
    final theme = TThemeBuilder.dark(TThemeData.defaultData());
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                ExampleCodeViewer.showCodeString(context, 'void main() {}'),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final blocks = tester.widgetList<Container>(
      find.descendant(
        of: find.byType(Markdown),
        matching: find.byType(Container),
      ),
    );
    expect(
      blocks
          .map((block) => block.decoration)
          .whereType<BoxDecoration>()
          .map((box) => box.color),
      contains(theme.cardTheme.color ?? theme.cardColor),
    );
    expect(
      ModalRoute.of(tester.element(find.byType(Markdown)))!.barrierColor,
      Colors.black54,
    );
  });

  testWidgets('缺失分组与代码资源明确提示而不抛出异常', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return Column(
              children: [
                TextButton(
                  onPressed: () =>
                      ExampleCodeViewer.showExamples(context, 'missing'),
                  child: const Text('group'),
                ),
                TextButton(
                  onPressed: () =>
                      ExampleCodeViewer.showAsset(context, 'missing.txt'),
                  child: const Text('asset'),
                ),
              ],
            );
          },
        ),
      ),
    );
    for (final label in ['group', 'asset']) {
      await tester.tap(find.text(label));
      await waitForDemoWidget(tester, find.text('暂无演示代码'));
      final message = find.text('暂无演示代码');
      expect(message, findsOneWidget);
      Navigator.of(tester.element(message)).pop();
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });
}
