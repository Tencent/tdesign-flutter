import 'dart:async';

import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import 'package:tdesign_flutter_example/base/example_base.dart';
import 'package:tdesign_flutter_example/base/example_code_viewer.dart';
import 'package:tdesign_flutter_example/page/fab/fab_page.dart';
import 'package:tdesign_flutter_example/provider/theme_mode_provider.dart';

import '../../demo_page_test_utils.dart';
import '../../support/review_golden.dart';

// 固定展示文本和行数，真实资源的选择与内容由 example_code_viewer_test.dart 验证。
const _panelCode = r'''import 'package:tdesign_flutter/tdesign_flutter.dart';

class FabIconOnlyExample extends StatelessWidget {
  const FabIconOnlyExample({super.key, required this.onSelected});

  final VoidCallback onSelected;

  static Widget buildFab(VoidCallback onPressed) {
    return TFab(onPressed: onPressed, semanticLabel: '增加');
  }

  @override
  Widget build(BuildContext context) => _selector('纯图标悬浮按钮');

  Widget _selector(String text) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: SizedBox(
      width: double.infinity,
      child: TButton(
        size: TButtonSize.large,
        variant: TButtonVariant.outline,
        colorPreset: TButtonColorPreset.primary,
        onPressed: onSelected,
        child: Text(text),
      ),
    ),
  );
}
''';

const _spec = DemoPageTestSpec(
  name: 'code-viewer',
  title: 'Fab 悬浮按钮',
  page: TFabPage(),
  expectedTexts: [],
);

void main() {
  setUpAll(() async {
    await loadDemoGoldenFonts(_spec);
  });
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final stage in ['picker', 'panel']) {
      testWidgets('code $stage ${mode.name} golden', (tester) async {
        if (stage == 'picker') {
          await tester.runAsync(() => preloadDemoCodeGroup('fab'));
        }
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final model = ExamplePageModel(
          text: _spec.title,
          name: 'fab',
          showAction: true,
          pageBuilder: (_, _) => const TFabPage(),
        );
        await tester.pumpWidget(
          RepaintBoundary(
            key: const ValueKey('code-viewer-app'),
            child: ChangeNotifierProvider(
              create: (_) => ThemeModeProvider(),
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: withDemoGoldenFonts(
                  TThemeBuilder.light(TThemeData.defaultData()),
                  _spec,
                ),
                darkTheme: withDemoGoldenFonts(
                  TThemeBuilder.dark(TThemeData.defaultData()),
                  _spec,
                ),
                themeMode: mode,
                home: ExamplePageInheritedTheme(
                  model: model,
                  child: const TFabPage(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        if (stage == 'picker') {
          await tester.tap(find.byIcon(TIcons.code));
          await waitForDemoWidget(tester, find.text('选择示例代码'));
          expect(find.text('选择示例代码'), findsOneWidget);
        } else {
          unawaited(
            ExampleCodeViewer.showCodeString(
              tester.element(find.byType(TFabPage)),
              _panelCode,
            ),
          );
          await waitForDemoWidget(tester, find.byType(Markdown));
          expect(find.byType(Markdown), findsOneWidget);
        }
        final goldenPath = 'goldens/code_${stage}_${mode.name}.png';
        final app = find.byKey(const ValueKey('code-viewer-app'));
        await captureGoldenEvidence(tester, app, goldenPath);
        await expectLater(app, matchesGoldenFile(goldenPath));
        await disposeDemoPage(tester);
      }, tags: 'golden');
    }
  }
}
