import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import 'package:tdesign_flutter_example/page/popover/popover_page.dart';

import '../demo_page_test_utils.dart';

const popoverDemoPageTestSpec = DemoPageTestSpec(
  name: 'popover',
  title: 'Popover 弹出气泡',
  page: TPopoverPage(),
  useAlignmentCjkFont: true,
  expectedTexts: [
    '01 组件类型',
    '带箭头的弹出气泡',
    '不带箭头的弹出气泡',
    '自定义内容弹出气泡',
    '02 组件样式',
    '深色',
    '浅色',
    '品牌色',
    '成功色',
    '警告色',
    '错误色',
    '顶部弹出气泡',
    '底部弹出气泡',
    '右侧弹出气泡',
    '左侧弹出气泡',
  ],
  componentType: TButton,
  expectedComponentCount: 21,
);

Future<void> openDemoPopover(WidgetTester tester, String label) async {
  final trigger = find.widgetWithText(TButton, label);
  final pageScrollable = find
      .descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      )
      .first;
  await tester.scrollUntilVisible(trigger, 240, scrollable: pageScrollable);
  await tester.pumpAndSettle();
  expect(trigger, findsOneWidget);

  final triggerCenterY = tester.getRect(trigger).center.dy;
  final distanceToCenter = triggerCenterY - 406;
  if (distanceToCenter.abs() > 1) {
    await tester.drag(pageScrollable, Offset(0, -distanceToCenter));
    await tester.pumpAndSettle();
  }

  await tester.tap(trigger);
  await tester.pumpAndSettle();
}
