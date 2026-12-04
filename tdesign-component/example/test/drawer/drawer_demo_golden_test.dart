import 'package:flutter_test/flutter_test.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../demo_page_test_utils.dart';
import 'drawer_demo_test_spec.dart';

void main() {
  registerDemoGoldenTests(drawerDemoPageTestSpec);

  const goldenCases = [
    ('basic', '基础抽屉'),
    ('icon', '带图标抽屉'),
    ('small_title', '小标题抽屉'),
    ('large_title', '大标题抽屉'),
    ('left', '左侧抽屉'),
    ('right', '右侧抽屉'),
    ('footer', '带底部插槽'),
  ];
  final registeredGoldenCases = {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) ...{
      'drawer:page:${mode.name}',
      'basic:pressed:${mode.name}',
    },
    for (final entry in goldenCases)
      for (final mode in [ThemeMode.light, ThemeMode.dark])
        '${entry.$1}:opened:${mode.name}',
  };

  test('Drawer Golden 注册集合覆盖所有公开场景', () {
    expect(registeredGoldenCases, expectedDrawerGoldenCases());
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('drawer basic ${mode.name} pressed golden', (tester) async {
      await pumpDemoPageAtPhoneViewport(tester, drawerDemoPageTestSpec, mode);
      await tester.tap(find.widgetWithText(TButton, '基础抽屉'));
      await tester.pumpAndSettle();

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('菜单一')),
      );
      await tester.pump();
      await expectLater(
        find.byType(Overlay),
        matchesGoldenFile(
          'goldens/drawer_basic_pressed_${mode.name}.png',
        ),
      );
      await gesture.up();
      await disposeDemoPage(tester);
    }, tags: 'golden');

    for (final entry in goldenCases) {
      testWidgets('drawer ${entry.$1} ${mode.name} opened golden', (
        tester,
      ) async {
        // Exercise the panel background at both vertical system insets.
        if (entry.$1 == 'left' || entry.$1 == 'right') {
          const padding = FakeViewPadding(top: 44, bottom: 34);
          tester.view.padding = padding;
          tester.view.viewPadding = padding;
          addTearDown(tester.view.resetPadding);
          addTearDown(tester.view.resetViewPadding);
        }
        await pumpDemoPageAtPhoneViewport(tester, drawerDemoPageTestSpec, mode);
        await tester.tap(find.widgetWithText(TButton, entry.$2));
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(Overlay),
          matchesGoldenFile(
            'goldens/drawer_${entry.$1}_opened_${mode.name}.png',
          ),
        );
        await disposeDemoPage(tester);
      }, tags: 'golden');
    }
  }
}
