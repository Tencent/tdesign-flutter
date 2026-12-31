import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/src/components/popover/t_popover_widget.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../demo_page_test_utils.dart';
import 'popover_demo_test_spec.dart';

void main() {
  registerDemoStructureTests(popoverDemoPageTestSpec);

  testWidgets('Popover 公开 Demo 的 21 个触发按钮均使用 large 尺寸', (tester) async {
    await pumpFullDemoPage(tester, popoverDemoPageTestSpec, ThemeMode.light);

    final buttons = tester.widgetList<TButton>(find.byType(TButton)).toList();
    expect(buttons, hasLength(21));
    expect(buttons.every((button) => button.size == TButtonSize.large), isTrue);
    await disposeDemoPage(tester);
  }, tags: 'demo');

  testWidgets('Popover 左右侧 6 个触发按钮使用官方 446rpx 宽度', (tester) async {
    await pumpFullDemoPage(tester, popoverDemoPageTestSpec, ThemeMode.light);

    for (final label in ['右侧上', '右侧中', '右侧下', '左侧上', '左侧中', '左侧下']) {
      final button = find.widgetWithText(TButton, label);
      expect(button, findsOneWidget);
      expect(tester.getSize(button).width, 223);
    }
    await disposeDemoPage(tester);
  }, tags: 'demo');

  testWidgets('Popover corner placements align with their triggers', (
    tester,
  ) async {
    await pumpDemoPageAtPhoneViewport(
      tester,
      popoverDemoPageTestSpec,
      ThemeMode.light,
    );
    Offset tl(Rect rect) => rect.topLeft;
    Offset tr(Rect rect) => rect.topRight;
    Offset bl(Rect rect) => rect.bottomLeft;
    Offset br(Rect rect) => rect.bottomRight;
    // Trigger corner, bubble corner and the gap between them.
    final corners = [
      ('顶部左', TPopoverPlacement.topLeft, tl, bl, const Offset(0, -12)),
      ('顶部右', TPopoverPlacement.topRight, tr, br, const Offset(0, -12)),
      ('底部左', TPopoverPlacement.bottomLeft, bl, tl, const Offset(0, 12)),
      ('底部右', TPopoverPlacement.bottomRight, br, tr, const Offset(0, 12)),
      ('右侧上', TPopoverPlacement.rightTop, tr, tl, const Offset(12, 0)),
      ('右侧下', TPopoverPlacement.rightBottom, br, bl, const Offset(12, 0)),
      ('左侧上', TPopoverPlacement.leftTop, tl, tr, const Offset(-12, 0)),
      ('左侧下', TPopoverPlacement.leftBottom, bl, br, const Offset(-12, 0)),
    ];
    for (final (label, placement, anchor, corner, gap) in corners) {
      await openDemoPopover(tester, label);
      final popover = tester.widget<TPopoverWidget>(
        find.byType(TPopoverWidget),
      );
      expect(popover.placement, placement, reason: label);
      final button = tester.getRect(find.widgetWithText(TButton, label));
      final content = tester.getRect(
        find.byKey(const Key('t-popover-content')),
      );
      expect(corner(content), anchor(button) + gap, reason: label);
      await tester.tapAt(const Offset(10, 100));
      await tester.pumpAndSettle();
    }
    await disposeDemoPage(tester);
  }, tags: 'demo');
}
