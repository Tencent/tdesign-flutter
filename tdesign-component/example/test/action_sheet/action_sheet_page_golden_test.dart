import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../demo_page_test_utils.dart';
import 'action_sheet_demo_test_spec.dart';

void main() {
  final registeredGoldenCases = {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) ...{
      'page:initial:${mode.name}',
      for (final scene in actionSheetDemoGoldenScenes)
        '${scene.id}:opened:${mode.name}',
    },
  };

  test('ActionSheet Golden 注册集合覆盖全部公开场景', () {
    expect(registeredGoldenCases, expectedActionSheetGoldenCases());
  });

  registerDemoGoldenTests(actionSheetDemoPageTestSpec);

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final scene in actionSheetDemoGoldenScenes) {
      testWidgets('action sheet ${scene.id} ${mode.name} opened golden', (
        tester,
      ) async {
        await _openScene(tester, mode, scene.trigger);

        await expectLater(
          find.byType(Overlay),
          matchesGoldenFile(
            'goldens/action_sheet_${scene.id}_opened_${mode.name}.png',
          ),
        );
        await disposeDemoPage(tester);
      }, tags: 'golden');
    }
  }
}

Future<void> _openScene(
  WidgetTester tester,
  ThemeMode mode,
  String triggerLabel,
) async {
  await pumpDemoPageAtPhoneViewport(tester, actionSheetDemoPageTestSpec, mode);
  final trigger = find.widgetWithText(TButton, triggerLabel);
  final scrollable = find.descendant(
    of: find.byType(CustomScrollView).first,
    matching: find.byType(Scrollable),
  );
  await tester.scrollUntilVisible(trigger, 200, scrollable: scrollable.first);
  await tester.ensureVisible(trigger);
  await tester.pumpAndSettle();
  await tester.tap(trigger);
  await tester.pumpAndSettle();
}
