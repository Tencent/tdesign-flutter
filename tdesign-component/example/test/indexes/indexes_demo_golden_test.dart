import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../demo_page_test_utils.dart';
import 'indexes_demo_test_spec.dart';

void main() {
  registerDemoGoldenTests(indexesDemoPageTestSpec);

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final style in ['letter', 'number', 'capsule']) {
      testWidgets('indexes $style ${mode.name} opened golden', (tester) async {
        setDemoVerticalSafeArea(tester);
        await pumpDemoPageAtPhoneViewport(
          tester,
          indexesDemoPageTestSpec,
          mode,
        );
        await tester.tap(find.byKey(ValueKey('indexes-$style-trigger')));
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(Overlay),
          matchesGoldenFile('goldens/indexes_${style}_opened_${mode.name}.png'),
        );
        await disposeDemoPage(tester);
      }, tags: 'golden');
    }

    // Capsule has a distinct selected anchor. Plain anchor changes are covered
    // by the letter and number interaction tests.
    testWidgets('indexes capsule_selected ${mode.name} golden', (tester) async {
      setDemoVerticalSafeArea(tester);
      await pumpDemoPageAtPhoneViewport(tester, indexesDemoPageTestSpec, mode);
      await tester.tap(find.byKey(const ValueKey('indexes-capsule-trigger')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(TIndexesList),
          matching: find.text('5'),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(Overlay),
        matchesGoldenFile('goldens/indexes_capsule_selected_${mode.name}.png'),
      );
      await disposeDemoPage(tester);
    }, tags: 'golden');
  }
}
