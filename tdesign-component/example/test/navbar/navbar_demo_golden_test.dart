import 'package:flutter_test/flutter_test.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../demo_page_test_utils.dart';
import 'navbar_demo_test_spec.dart';

void main() {
  final registeredGoldenCases = {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) ...{
      'navbar:page:${mode.name}',
      'search:entered:${mode.name}',
    },
  };

  test('Navbar Golden 注册集合覆盖全部页面与独立视觉结果', () {
    expect(registeredGoldenCases, expectedNavBarGoldenCases());
  });

  registerDemoPageTests(navbarDemoPageTestSpec);

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('navbar search entered ${mode.name} golden', (tester) async {
      await pumpFullDemoPage(tester, navbarDemoPageTestSpec, mode);
      final searchField = find.descendant(
        of: find.byKey(const Key('navbar-demo-search')),
        matching: find.byType(EditableText),
      );
      await tester.enterText(searchField, 'Navbar');
      await tester.pump();
      tester.testTextInput.hide();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();

      await expectLater(
        find.byKey(const ValueKey('navbar-demo-page')),
        matchesGoldenFile('goldens/navbar_search_entered_${mode.name}.png'),
      );
      await disposeDemoPage(tester);
    }, tags: 'golden');
  }
}
