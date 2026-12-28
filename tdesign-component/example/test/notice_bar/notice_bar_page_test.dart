import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import 'package:tdesign_flutter_example/base/example_widget.dart';

import '../demo_page_test_utils.dart';
import 'notice_bar_demo_test_spec.dart';

void main() {
  testWidgets('公开 Demo 按示例分组组合', (tester) async {
    await pumpFullDemoPage(tester, noticeBarDemoPageTestSpec, ThemeMode.light);

    final page = tester.widget<ExamplePage>(find.byType(ExamplePage));
    expect(page.showTestModule, isTrue);
    expect(page.children.map((module) => module.title), [
      '组件类型',
      '组件状态',
      '可滚动公告栏',
    ]);
    expect(page.children[0].children.map((item) => item.desc), [
      '纯文字的公告栏',
      '带图标的公告栏',
      '带关闭的公告栏',
      '带入口的公告栏',
      '自定义样式的公告栏',
      '自定义内容的公告栏',
    ]);
    expect(
      page.children[1].children.single.desc,
      '公告栏类型有普通（info）、警示（warning）、成功（success）、错误（error）',
    );
    expect(
      page.children[2].children.single.desc,
      '可滚动公告栏有水平（horizontal）和垂直（vertical）',
    );
    expect(
      tester.widget<ExamplePage>(find.byType(ExamplePage)).showTestModule,
      isTrue,
    );
    expect(tester.takeException(), isNull);
    await disposeDemoPage(tester);
  });

  testWidgets('公开实例的数量、顺序与关键参数一致', (tester) async {
    await pumpFullDemoPage(tester, noticeBarDemoPageTestSpec, ThemeMode.light);

    final notices = tester
        .widgetList<TNoticeBar>(find.byType(TNoticeBar))
        .toList();
    expect(notices, hasLength(14));

    expect(notices[0].content, '这是一条普通的通知信息');
    expect(notices[0].prefix, isA<SizedBox>());
    expect(notices[1].content, '提示文字描述提示文字描述提示文字描述');
    expect((notices[1].prefix! as Icon).icon, TIcons.error_circle_filled);
    expect(notices[2].prefix, isNull);
    expect(notices[2].suffixIcon, TIcons.close);

    expect(notices[3].operation, isA<TLink>());
    expect(notices[3].suffixIcon, TIcons.chevron_right);
    expect(notices[4].prefix, isNull);
    expect(notices[4].suffixIcon, TIcons.chevron_right);
    expect((notices[5].prefix! as Icon).icon, TIcons.sound);
    expect(notices[5].suffixIcon, TIcons.chevron_right);
    expect(notices[6].operation, isA<TLink>());
    expect(notices[6].suffixIcon, TIcons.close);

    expect(notices.sublist(7, 11).map((notice) => notice.content), [
      '默认状态公告栏默认状态公告栏',
      '成功状态公告栏成功状态公告栏',
      '警示状态公告栏警示状态公告栏',
      '错误状态公告栏错误状态公告栏',
    ]);
    expect(notices.sublist(7, 11).map((notice) => notice.status), [
      TNoticeBarStatus.info,
      TNoticeBarStatus.success,
      TNoticeBarStatus.warning,
      TNoticeBarStatus.error,
    ]);

    expect(notices[11].marquee, isTrue);
    expect(notices[11].speed, 80);
    expect(notices[11].prefix, isA<SizedBox>());
    expect(notices[12].marquee, isTrue);
    expect(notices[12].speed, 60);
    expect(notices[12].prefix, isNull);
    expect(notices[13].direction, Axis.vertical);
    expect((notices[13].prefix! as Icon).icon, TIcons.sound);
    expect(notices[13].marquee, isFalse);
    expect(notices[13].interval, const Duration(seconds: 3));
    expect(notices[13].items, [
      '君不见',
      '高堂明镜悲白发',
      '朝如青丝暮成雪',
      '人生得意须尽欢',
      '莫使金樽空对月',
    ]);

    expect(tester.takeException(), isNull);
    await disposeDemoPage(tester);
  });

  testWidgets('公开场景与契约双向一致', (tester) async {
    await pumpFullDemoPage(tester, noticeBarDemoPageTestSpec, ThemeMode.light);
    final page = tester.widget<ExamplePage>(find.byType(ExamplePage));
    final actual = [
      for (final module in page.children)
        for (final item in module.children) '${module.title}/${item.desc}',
    ];
    final expected = noticeBarDemoScenarios
        .map((scenario) => '${scenario.group}/${scenario.label}')
        .toList();
    expect(actual, expected);
    expect(
      noticeBarDemoScenarios.map((scenario) => scenario.id).toSet(),
      hasLength(noticeBarDemoScenarios.length),
    );
    await disposeDemoPage(tester);
  });

  testWidgets('所有公开操作都触发对应反馈，垂直公告会轮播', (tester) async {
    await pumpFullDemoPage(tester, noticeBarDemoPageTestSpec, ThemeMode.light);
    final notices = find.byType(TNoticeBar);

    await tester.tap(
      find.descendant(of: notices.at(2), matching: find.byIcon(TIcons.close)),
    );
    await tester.pump();
    expect(find.text('点击了关闭按钮'), findsOneWidget);
    TToast.dismissAll();
    await tester.pump();

    await tester.tap(
      find.descendant(of: notices.at(3), matching: find.text('详情')),
    );
    await tester.pump();
    expect(find.text('点击了详情'), findsOneWidget);
    TToast.dismissAll();
    await tester.pump();

    await tester.tap(
      find.descendant(
        of: notices.at(4),
        matching: find.byIcon(TIcons.chevron_right),
      ),
    );
    await tester.pump();
    expect(find.text('点击了入口图标'), findsOneWidget);
    TToast.dismissAll();
    await tester.pump();

    await tester.tap(
      find.descendant(of: notices.at(6), matching: find.text('详情')),
    );
    await tester.pump();
    expect(find.text('点击了详情'), findsOneWidget);
    TToast.dismissAll();
    await tester.pump();

    expect(find.text('君不见'), findsWidgets);
    final nextItemTop = tester.getRect(find.text('高堂明镜悲白发').first).top;
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('高堂明镜悲白发'), findsWidgets);
    expect(tester.getRect(find.text('高堂明镜悲白发').first).top, isNot(nextItemTop));
    await disposeDemoPage(tester);
  });
}
