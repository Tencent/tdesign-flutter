import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../demo_page_test_utils.dart';
import 'picker_demo_test_spec.dart';

void main() {
  setUpAll(() => loadDemoGoldenFonts(pickerDemoPageTestSpec));

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('picker ${mode.name} Demo golden', (tester) async {
      await pumpDemoPageAtPhoneViewport(
        tester,
        pickerDemoPageTestSpec,
        mode,
        height: 776,
      );
      await expectLater(
        find.byKey(const ValueKey('picker-demo-page')),
        matchesGoldenFile('goldens/picker_page_${mode.name}.png'),
      );
      await disposeDemoPage(tester);
    }, tags: 'golden');
  }

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('picker ${mode.name} bottom safe area opened golden', (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.resetPadding);
      await pumpDemoPageAtPhoneViewport(tester, pickerDemoPageTestSpec, mode);
      final trigger = find.byKey(const ValueKey('picker-city-trigger'));
      await tester.ensureVisible(trigger);
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Overlay),
        matchesGoldenFile('goldens/picker_safe_area_${mode.name}.png'),
      );
      await disposeDemoPage(tester);
    }, tags: 'golden');

    testWidgets('picker linked changes ${mode.name} golden', (tester) async {
      await pumpDemoPageAtPhoneViewport(tester, pickerDemoPageTestSpec, mode);
      final trigger = find.byKey(const ValueKey('picker-area-trigger'));
      await tester.ensureVisible(trigger);
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      final panel = find.byKey(const ValueKey('picker-area-panel'));
      const expected = [
        ['beijing', 'beijing', 'dongcheng'],
        ['guangdong', 'shaoguan', 'zhenjiang'],
        ['guangdong', 'shenzhen', 'nanshan'],
      ];
      for (final column in [2, 1, 0]) {
        await tester.drag(
          find.byType(ListWheelScrollView).at(column),
          const Offset(0, 40),
        );
        await tester.pumpAndSettle();
        expect(tester.widget<TPicker>(panel).value, expected[column]);
        expect(tester.takeException(), isNull);
      }
      await expectLater(
        find.byType(Overlay),
        matchesGoldenFile(
          'goldens/picker_area_changed_column_0_${mode.name}.png',
        ),
      );
      await disposeDemoPage(tester);
    }, tags: 'golden');
    // The city popup is already captured with a nonzero bottom inset.
    for (final id in ['time', 'area', 'title', 'without-title']) {
      testWidgets('picker $id ${mode.name} opened golden', (tester) async {
        await pumpDemoPageAtPhoneViewport(tester, pickerDemoPageTestSpec, mode);
        final trigger = find.byKey(ValueKey('picker-$id-trigger'));
        for (var attempt = 0; attempt < 12; attempt++) {
          if (trigger.evaluate().isNotEmpty &&
              tester.getRect(trigger).bottom < 760) {
            break;
          }
          await tester.drag(
            find.byType(CustomScrollView).first,
            const Offset(0, -240),
          );
          await tester.pumpAndSettle();
        }
        expect(trigger, findsOneWidget);
        await tester.tap(trigger);
        await tester.pumpAndSettle();
        expect(find.byType(TPicker), findsWidgets);
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(Overlay),
          matchesGoldenFile('goldens/picker_${id}_opened_${mode.name}.png'),
        );
        await disposeDemoPage(tester);
      }, tags: 'golden');
    }
  }
}
