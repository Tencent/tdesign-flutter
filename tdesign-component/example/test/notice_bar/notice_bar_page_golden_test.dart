import 'package:flutter_test/flutter_test.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../demo_page_test_utils.dart';
import 'notice_bar_demo_test_spec.dart';

void main() {
  registerDemoGoldenTests(noticeBarDemoPageTestSpec);

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('notice bar scroll ${mode.name} post action golden', (
      tester,
    ) async {
      await pumpFullDemoPage(tester, noticeBarDemoPageTestSpec, mode);
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('高堂明镜悲白发'), findsWidgets);
      await expectLater(
        find.byKey(const ValueKey('notice_bar-demo-page')),
        matchesGoldenFile(
          'goldens/notice_bar_scroll_post_action_${mode.name}.png',
        ),
      );
      await disposeDemoPage(tester);
    }, tags: 'golden');
  }
}
