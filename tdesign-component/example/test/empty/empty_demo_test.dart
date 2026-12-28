import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import 'package:tdesign_flutter_example/base/example_widget.dart';
import 'package:tdesign_flutter_example/page/empty/empty_page.dart';

import '../demo_page_test_utils.dart';

const emptyDemoSpec = DemoPageTestSpec(
  name: 'empty',
  title: 'Empty 空状态',
  page: TEmptyPage(),
  expectedTexts: ['图标空状态', '自定义图片空状态', '带操作空状态', '描述文字', '操作按钮'],
  componentType: TEmpty,
  expectedComponentCount: 3,
  precacheAssetImages: ['assets/img/empty.png'],
);

void main() {
  registerDemoStructureTests(emptyDemoSpec);

  testWidgets('公开实例顺序与内容组合符合设计稿', (tester) async {
    await pumpFullDemoPage(tester, emptyDemoSpec, ThemeMode.light);
    final page = tester.widget<ExamplePage>(find.byType(ExamplePage));
    expect(page.children.single.title, '组件类型');
    expect(page.children.single.children.map((item) => item.desc), [
      '图标空状态',
      '自定义图片空状态',
      '带操作空状态',
    ]);
    final empties = tester.widgetList<TEmpty>(find.byType(TEmpty)).toList();
    expect(empties[0].image, isNull);
    expect(empties[1].image, isNotNull);
    expect(empties[1].emptyText, '描述文字');
    final imageBox = empties[1].image! as SizedBox;
    expect(imageBox.width, 120);
    expect(imageBox.height, 120);
    final imageContainer = imageBox.child! as Container;
    expect(
      (imageContainer.decoration! as BoxDecoration).color,
      TThemeData.defaultData().bgColorSecondaryContainer,
    );
    expect(empties[2].operation, isA<TButton>());
  }, tags: 'demo');
}
