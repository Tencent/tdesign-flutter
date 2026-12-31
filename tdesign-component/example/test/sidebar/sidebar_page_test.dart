import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import 'package:tdesign_flutter_example/page/sidebar/sidebar_pagination_example.dart';
import 'package:tdesign_flutter_example/provider/theme_mode_provider.dart';

import '../demo_page_test_utils.dart';
import 'sidebar_demo_test_spec.dart';

void main() {
  testWidgets('SideBar 公开入口与锚点详情对齐设计数据', (tester) async {
    await pumpDemoPageAtPhoneViewport(
      tester,
      sidebarDemoPageTestSpec,
      ThemeMode.light,
    );

    expect(find.text('非通栏选项样式'), findsOneWidget);
    expect(find.text('延迟加载'), findsNothing);
    await tester.tap(find.text('锚点用法'));
    await tester.pumpAndSettle();

    final sideBar = tester.widget<TSideBar>(find.byType(TSideBar));
    expect(sideBar.width, 103);
    expect(sideBar.value, 1);
    expect(sideBar.variant, TSideBarVariant.line);
    expect(sideBar.children, hasLength(10));
    expect(sideBar.children[1].badge?.variant, TBadgeVariant.dot);
    expect(sideBar.children[2].badge?.label, '8');

    await tester.tap(find.text('选项').at(2));
    await tester.pumpAndSettle();
    expect(tester.widget<TSideBar>(find.byType(TSideBar)).value, 2);
  });

  testWidgets('SideBar 切页详情使用 48dp 圆角方图', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeModeProvider(),
        child: MaterialApp(
          theme: ThemeData(extensions: [TThemeData.defaultData()]),
          home: const TSideBarPaginationPage(),
        ),
      ),
    );
    await tester.pump();

    final images = tester.widgetList<TImage>(find.byType(TImage));
    expect(images, isNotEmpty);
    expect(
      images.every((image) => image.shape == TImageShape.roundedSquare),
      isTrue,
    );
    expect(images.every((image) => image.fit == BoxFit.cover), isTrue);
    expect(images.every((image) => image.width == 48), isTrue);
    expect(images.every((image) => image.height == 48), isTrue);
  });

  testWidgets('SideBar 切页禁用项点击后保持当前页', (tester) async {
    expect(sideBarFunctionalOnlyCases['pagination_disabled'], '禁用项点击后没有独立视觉结果');
    await pumpDemoPageAtPhoneViewport(
      tester,
      sidebarPaginationDemoTestSpec,
      ThemeMode.light,
    );

    final sideBar = find.byType(TSideBar);
    expect(tester.widget<TSideBar>(sideBar).value, 1);
    await tester.tap(
      find.descendant(of: sideBar, matching: find.text('选项')).at(4),
    );
    await tester.pumpAndSettle();

    expect(tester.widget<TSideBar>(sideBar).value, 1);
  });
}
