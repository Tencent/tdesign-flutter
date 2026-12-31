import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/src/components/sidebar/t_wrap_sidebar_item.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

void main() {
  Widget wrapWithTheme(
    Widget child, {
    TSideBarThemeData? sideBarTheme,
    bool useMaterial3 = true,
    Brightness brightness = Brightness.light,
  }) {
    final token = TThemeData.defaultData();
    return MaterialApp(
      theme: ThemeData(
        useMaterial3: useMaterial3,
        brightness: brightness,
        extensions: [
          if (brightness == Brightness.dark)
            token.dark ?? token
          else
            token.light,
          ?sideBarTheme,
        ],
      ),
      home: Scaffold(body: child),
    );
  }

  List<TSideBarItem> buildItems({int count = 5}) {
    return List.generate(
      count,
      (i) => TSideBarItem(value: i, label: '选项${i + 1}'),
    );
  }

  for (final dark in [false, true]) {
    testWidgets('tag选中块按设计使用6px，邻项反向角保持9px dark=$dark', (tester) async {
      final defaults = TThemeData.defaultData();
      final tokens = ValueNotifier(dark ? defaults.dark! : defaults);
      const tagKey = ValueKey('design-selected-tag');
      const lineKey = ValueKey('unchanged-line-corner');
      await tester.pumpWidget(
        ValueListenableBuilder<TThemeData>(
          valueListenable: tokens,
          builder: (context, value, child) => MaterialApp(
            themeAnimationDuration: Duration.zero,
            theme: ThemeData(
              brightness: dark ? Brightness.dark : Brightness.light,
              extensions: [value],
            ),
            home: const Scaffold(
              body: Center(
                child: SizedBox(
                  width: 160,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TWrapSideBarItem(
                        key: tagKey,
                        variant: TSideBarVariant.tag,
                        label: '选中',
                        value: 1,
                        disabled: false,
                        selected: true,
                      ),
                      TWrapSideBarItem(
                        key: lineKey,
                        variant: TSideBarVariant.line,
                        label: '相邻',
                        value: 2,
                        disabled: false,
                        topAdjacent: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      BorderRadiusGeometry? radius(Key key) => tester
          .widgetList<Container>(
            find.descendant(
              of: find.byKey(key),
              matching: find.byType(Container),
            ),
          )
          .map((w) => w.decoration)
          .whereType<BoxDecoration>()
          .singleWhere((d) => d.borderRadius != null)
          .borderRadius;
      const lineRadius = BorderRadius.only(topRight: Radius.circular(9));
      expect(radius(tagKey), BorderRadius.circular(6));
      expect(radius(lineKey), lineRadius);
      final original = tester.element(find.byKey(tagKey));
      tokens.value = tokens.value.copyWith(
        radiusMap: {'radiusSmall': 19, 'radiusLarge': 27},
      );
      await tester.pumpAndSettle();
      expect(radius(tagKey), BorderRadius.circular(6));
      expect(radius(lineKey), lineRadius);
      tokens.value = tokens.value.copyWith(radiusMap: {'radiusDefault': 13});
      await tester.pumpAndSettle();
      expect(radius(tagKey), BorderRadius.circular(13));
      expect(radius(lineKey), lineRadius);
      expect(tester.element(find.byKey(tagKey)), same(original));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      tokens.dispose();
    });
  }

  group('TSideBarItem', () {
    test('默认构造', () {
      const item = TSideBarItem();
      expect(item.value, -1);
      expect(item.label, '');
      expect(item.disabled, false);
      expect(item.badge, null);
      expect(item.icon, null);
    });

    test('带参数构造', () {
      const item = TSideBarItem(value: 1, label: '选项', disabled: true);
      expect(item.value, 1);
      expect(item.label, '选项');
      expect(item.disabled, true);
    });
  });

  group('TSideBarVariant', () {
    test('枚举值', () {
      expect(TSideBarVariant.values.length, 2);
      expect(TSideBarVariant.values, contains(TSideBarVariant.line));
      expect(TSideBarVariant.values, contains(TSideBarVariant.tag));
    });
  });

  group('TSideBarThemeData', () {
    test('默认构造', () {
      const data = TSideBarThemeData();
      expect(data.selectedTextStyle, null);
    });

    test('copyWith', () {
      const data = TSideBarThemeData(textStyle: TextStyle(color: Colors.grey));
      final copied = data.copyWith(
        selectedTextStyle: const TextStyle(color: Colors.red),
      );
      expect(copied.selectedTextStyle?.color, Colors.red);
      expect(copied.textStyle?.color, Colors.grey);
    });

    test('lerp', () {
      const data1 = TSideBarThemeData(
        selectedTextStyle: TextStyle(color: Colors.red),
      );
      const data2 = TSideBarThemeData(
        selectedTextStyle: TextStyle(color: Colors.blue),
      );
      final lerped = data1.lerp(data2, 0.5);
      expect(lerped.selectedTextStyle?.color, isA<Color>());
    });

    test('lerp 非 TSideBarThemeData 返回自身', () {
      const data = TSideBarThemeData(
        selectedTextStyle: TextStyle(color: Colors.red),
      );
      final lerped = data.lerp(null, 0.5);
      expect(lerped, same(data));
    });
  });

  group('TSideBar 基础渲染', () {
    testWidgets('badge 配置由 SideBar 绑定到标签锚点', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TSideBar(
            value: 0,
            children: [
              TSideBarItem(
                value: 0,
                label: '选项',
                badge: TBadgeConfig(label: '1'),
              ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(TBadge), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('基础渲染', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TSideBar(value: 0, children: buildItems(), onChanged: (_) {}),
        ),
      );
      expect(find.byType(TSideBar), findsOneWidget);
      expect(find.text('选项1'), findsOneWidget);
      expect(find.text('选项5'), findsOneWidget);
      expect(tester.getSize(find.byType(TSideBar)).width, 103);
    });

    testWidgets('value 指定选中项', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TSideBar(value: 2, children: buildItems(), onChanged: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      final dynamic state = tester.state(find.byType(TSideBar));
      expect(state.currentValue, 2);
      expect(state.currentIndex, 2);
    });

    testWidgets('空 children 不崩溃', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(const TSideBar(value: 0, children: [])),
      );
      expect(find.byType(TSideBar), findsOneWidget);
    });

    testWidgets('重复 value 不复用 GlobalKey', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TSideBar(
            value: -1,
            children: const [
              TSideBarItem(label: '默认一'),
              TSideBarItem(label: '默认二'),
            ],
            onChanged: (_) {},
          ),
        ),
      );

      expect(find.text('默认一'), findsOneWidget);
      expect(find.text('默认二'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('value 无匹配项时不选中', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TSideBar(value: 99, children: buildItems(), onChanged: (_) {}),
        ),
      );
      final dynamic state = tester.state(find.byType(TSideBar));
      expect(state.currentValue, isNull);
      expect(state.currentIndex, isNull);
    });
  });

  group('TSideBar 样式与 Theme', () {
    final colorCases = <String, ({TSideBarThemeData? theme, Color? expected})>{
      '默认颜色': (theme: null, expected: null),
      '仅 Theme 字号回退 Token': (
        theme: const TSideBarThemeData(
          selectedTextStyle: TextStyle(fontSize: 18),
        ),
        expected: null,
      ),
      'Theme 文字样式颜色': (
        theme: const TSideBarThemeData(
          selectedTextStyle: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.w700,
          ),
        ),
        expected: Colors.red,
      ),
      '显式选中色与字号': (
        theme: const TSideBarThemeData(
          selectedTextStyle: TextStyle(fontSize: 18, color: Colors.green),
        ),
        expected: Colors.green,
      ),
    };
    for (final entry in colorCases.entries) {
      for (final useMaterial3 in [false, true]) {
        for (final brightness in Brightness.values) {
          testWidgets('${entry.key} M3=$useMaterial3 $brightness', (
            tester,
          ) async {
            final data = entry.value;
            await tester.pumpWidget(
              wrapWithTheme(
                TSideBar(
                  value: 0,
                  onChanged: (_) {},
                  children: const [
                    TSideBarItem(value: 0, label: '选中', icon: Icons.star),
                  ],
                ),
                sideBarTheme: data.theme,
                useMaterial3: useMaterial3,
                brightness: brightness,
              ),
            );
            final expectedColor =
                data.expected ??
                tester.element(find.byType(TSideBar)).tTheme.brandColor;
            final indicator = find.byWidgetPredicate(
              (widget) =>
                  widget is Container &&
                  widget.constraints?.minWidth == 3 &&
                  widget.constraints?.minHeight == 14,
            );
            expect(indicator, findsOneWidget);
            final decoration =
                tester.widget<Container>(indicator).decoration!
                    as BoxDecoration;
            expect(decoration.color, expectedColor);
            expect(tester.getSize(indicator), const Size(3, 14));
            expect(decoration.borderRadius, BorderRadius.circular(4));
            expect(
              tester.widget<Icon>(find.byIcon(Icons.star)).color,
              expectedColor,
            );
            final label = tester.widget<Text>(find.text('选中'));
            expect(label.style!.color, expectedColor);
            expect(
              label.style!.fontSize,
              data.theme?.selectedTextStyle?.fontSize ?? 16,
            );
            expect(
              label.style!.fontWeight,
              data.theme?.selectedTextStyle?.fontWeight ?? FontWeight.w600,
            );
            expect(tester.takeException(), isNull);
          });
        }
      }
    }

    testWidgets('line 样式', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TSideBar(
            value: 0,
            variant: TSideBarVariant.line,
            children: buildItems(),
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.byType(TSideBar), findsOneWidget);
    });

    testWidgets('tag 样式', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TSideBar(
            value: 0,
            variant: TSideBarVariant.tag,
            children: buildItems(),
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.byType(TSideBar), findsOneWidget);
    });

    testWidgets('ThemeData 只设置可继承视觉值', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TSideBar(value: 0, children: buildItems(), onChanged: (_) {}),
          sideBarTheme: const TSideBarThemeData(
            textStyle: TextStyle(color: Colors.grey),
            selectedBgColor: Colors.blue,
            unSelectedBgColor: Colors.white,
            selectedTextStyle: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
            contentPadding: EdgeInsets.all(8),
          ),
        ),
      );
      final sideBar = tester.widget<TSideBar>(find.byType(TSideBar));
      expect(sideBar.variant, TSideBarVariant.line);
      expect(sideBar.width, 103);
    });

    testWidgets('组件 Theme 控制全部视觉字段，实例保留 height', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TSideBar(
            value: 0,
            children: buildItems(),
            onChanged: (_) {},
            height: 300,
          ),
          sideBarTheme: const TSideBarThemeData(
            textStyle: TextStyle(color: Colors.green),
            selectedBgColor: Colors.yellow,
            unSelectedBgColor: Colors.black12,
            selectedTextStyle: TextStyle(color: Colors.purple),
            contentPadding: EdgeInsets.all(4),
          ),
        ),
      );
      expect(find.byType(TSideBar), findsOneWidget);
    });
  });

  group('TSideBar 交互', () {
    testWidgets('选中与禁用状态写入逐项语义', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TSideBar(
            value: 0,
            children: const [
              TSideBarItem(value: 0, label: '已选'),
              TSideBarItem(value: 1, label: '禁用', disabled: true),
            ],
            onChanged: (_) {},
          ),
        ),
      );

      final selected = tester.widget<Semantics>(
        find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.label == '已选',
        ),
      );
      final disabled = tester.widget<Semantics>(
        find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.label == '禁用',
        ),
      );
      expect(selected.properties.selected, isTrue);
      expect(disabled.properties.enabled, isFalse);
    });

    testWidgets('点击触发 onChanged 但不自行改选中态', (tester) async {
      int? changedValue;
      await tester.pumpWidget(
        wrapWithTheme(
          TSideBar(
            value: 0,
            children: buildItems(),
            onChanged: (value) => changedValue = value,
          ),
        ),
      );
      await tester.tap(find.text('选项3'));
      await tester.pumpAndSettle();
      final dynamic state = tester.state(find.byType(TSideBar));
      expect(changedValue, 2);
      expect(state.currentValue, 0);
    });

    testWidgets('父级回写 value 后同步高亮', (tester) async {
      var value = 0;
      late StateSetter setState;
      await tester.pumpWidget(
        wrapWithTheme(
          StatefulBuilder(
            builder: (context, setter) {
              setState = setter;
              return TSideBar(
                value: value,
                children: buildItems(),
                onChanged: (next) => setState(() => value = next),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('选项4'));
      await tester.pumpAndSettle();
      final dynamic state = tester.state(find.byType(TSideBar));
      expect(state.currentValue, 3);
      expect(state.currentIndex, 3);
    });

    testWidgets('disabled 项不可点击', (tester) async {
      int? selectedValue;
      await tester.pumpWidget(
        wrapWithTheme(
          TSideBar(
            value: 0,
            children: const [
              TSideBarItem(value: 0, label: '可用'),
              TSideBarItem(value: 1, label: '禁用', disabled: true),
            ],
            onChanged: (value) => selectedValue = value,
          ),
        ),
      );
      await tester.tap(find.text('禁用'));
      await tester.pumpAndSettle();
      expect(selectedValue, null);
    });

    testWidgets('重复点击当前项不触发 onChanged', (tester) async {
      var callCount = 0;
      await tester.pumpWidget(
        wrapWithTheme(
          TSideBar(
            value: 0,
            children: buildItems(),
            onChanged: (_) => callCount++,
          ),
        ),
      );
      await tester.tap(find.text('选项1'));
      await tester.pumpAndSettle();
      expect(callCount, 0);
    });

    testWidgets('onChanged 为 null 时禁用整栏', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(TSideBar(value: 0, children: buildItems())),
      );
      final opacity = tester.widget<AnimatedOpacity>(
        find.byType(AnimatedOpacity),
      );
      expect(opacity.opacity, 0.4);
      final item = tester.widget<Semantics>(
        find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.label == '选项1',
        ),
      );
      expect(item.properties.enabled, isFalse);
    });
  });

  group('TSideBar loading', () {
    testWidgets('loading 状态', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TSideBar(value: 0, loading: true, children: buildItems()),
        ),
      );
      expect(find.byType(TLoading), findsOneWidget);
    });

    testWidgets('自定义 loadingWidget', (tester) async {
      const loadingKey = Key('loading');
      await tester.pumpWidget(
        wrapWithTheme(
          TSideBar(
            value: 0,
            loading: true,
            loadingWidget: const Text('加载中', key: loadingKey),
            children: buildItems(),
          ),
        ),
      );
      expect(find.byKey(loadingKey), findsOneWidget);
    });
  });

  group('TWrapSideBarItem 覆盖率补充', () {
    testWidgets('line 样式未选中且未指定 unSelectedBgColor', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TWrapSideBarItem(
            variant: TSideBarVariant.line,
            label: '短',
            value: 1,
            disabled: false,
          ),
        ),
      );
      expect(find.byType(TWrapSideBarItem), findsOneWidget);
    });

    testWidgets('默认文案度量由 TDesign Token 控制', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TWrapSideBarItem(
            variant: TSideBarVariant.line,
            label: '默认',
            value: 1,
            disabled: false,
          ),
        ),
      );

      final text = tester.widget<Text>(find.text('默认'));
      final token = TThemeData.defaultData();
      expect(text.style?.fontSize, token.fontBodyLarge?.size);
      expect(text.style?.height, token.fontBodyLarge?.height);
    });

    testWidgets('选中且设置 selectedTextStyle 颜色', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TWrapSideBarItem(
            variant: TSideBarVariant.line,
            label: '选',
            value: 2,
            selected: true,
            disabled: false,
            icon: Icons.star,
            selectedTextStyle: TextStyle(color: Colors.red),
          ),
        ),
      );
      expect(find.byType(TWrapSideBarItem), findsOneWidget);
    });

    testWidgets('未选中项应用组件 Theme textStyle', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TSideBar(
            value: 1,
            children: [
              TSideBarItem(value: 1, label: '选中'),
              TSideBarItem(value: 2, label: '自定义', icon: Icons.star),
            ],
            onChanged: null,
          ),
          sideBarTheme: const TSideBarThemeData(
            textStyle: TextStyle(fontSize: 18, color: Colors.green),
            selectedTextStyle: TextStyle(color: Colors.red),
          ),
        ),
      );

      expect(tester.widget<Text>(find.text('自定义')).style?.fontSize, 18);
      expect(tester.widget<Text>(find.text('自定义')).style?.color, Colors.green);
      expect(tester.widget<Text>(find.text('选中')).style?.color, Colors.red);
    });

    testWidgets('带图标和 badge 时保留主行内容', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TWrapSideBarItem(
            variant: TSideBarVariant.line,
            label: '短',
            value: 3,
            disabled: false,
            icon: Icons.star,
            badge: TBadgeConfig(label: '1'),
          ),
        ),
      );
      expect(find.byType(TWrapSideBarItem), findsOneWidget);
      final icon = tester.getRect(find.byIcon(Icons.star));
      final label = tester.getRect(find.text('短'));
      final badgeLabel = tester.getRect(find.text('1'));
      expect(icon.right, lessThanOrEqualTo(label.left));
      expect(badgeLabel.top, lessThan(label.top));
      expect(badgeLabel.center.dx, greaterThanOrEqualTo(label.right));
      expect(badgeLabel.center.dx - label.right, lessThanOrEqualTo(12));
    });

    testWidgets('长标签与浮层 badge 可共同渲染', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TWrapSideBarItem(
            variant: TSideBarVariant.line,
            label: '很长很长的标签内容xxx',
            value: 4,
            disabled: false,
            badge: TBadgeConfig(label: '9'),
          ),
        ),
      );
      expect(find.byType(TWrapSideBarItem), findsOneWidget);
      expect(find.text('很长很长的标签内容xxx'), findsOneWidget);
      expect(find.byType(TBadge), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('长标签在窄宽度下保持单行省略', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const Center(
            child: SizedBox(
              width: 120,
              child: TWrapSideBarItem(
                variant: TSideBarVariant.line,
                label: '这是一个非常非常长的侧边栏标题',
                value: 5,
                disabled: false,
                badge: TBadgeConfig(label: '9'),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final text = tester.widget<Text>(find.text('这是一个非常非常长的侧边栏标题'));
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
    });
  });

  group('内部展示项映射', () {
    testWidgets('findSideItem 可按 value 查找当前展示项', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TSideBar(value: 0, children: buildItems(count: 3), onChanged: (_) {}),
        ),
      );
      final dynamic state = tester.state(find.byType(TSideBar));
      final dynamic item = state.findSideItem(2);
      expect(item.value, 2);
      expect(item.index, 2);
    });

    testWidgets('didUpdateWidget children 和 value 变化', (tester) async {
      var count = 3;
      var value = 0;
      late StateSetter setState;
      await tester.pumpWidget(
        wrapWithTheme(
          StatefulBuilder(
            builder: (context, setter) {
              setState = setter;
              return TSideBar(
                children: buildItems(count: count),
                value: value,
                onChanged: (_) {},
              );
            },
          ),
        ),
      );
      setState(() {
        count = 5;
        value = 4;
      });
      await tester.pumpAndSettle();
      final dynamic state = tester.state(find.byType(TSideBar));
      expect(state.currentValue, 4);
    });

    testWidgets('value 更新到超出视口项触发滚动路径', (tester) async {
      var value = 0;
      late StateSetter setState;
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(
            height: 120,
            child: StatefulBuilder(
              builder: (context, setter) {
                setState = setter;
                return TSideBar(
                  children: buildItems(count: 20),
                  value: value,
                  onChanged: (_) {},
                );
              },
            ),
          ),
        ),
      );
      setState(() => value = 10);
      await tester.pumpAndSettle();
      expect(find.byType(TSideBar), findsOneWidget);
      final sideBarRect = tester.getRect(find.byType(TSideBar));
      final selectedCenter = tester.getCenter(find.text('选项11'));
      expect(
        selectedCenter.dy,
        inInclusiveRange(sideBarRect.top, sideBarRect.bottom),
      );
    });

    testWidgets('滚动中列表缩短后滚动到最新选中项', (tester) async {
      Widget sideBar(int value, {int count = 200}) => wrapWithTheme(
        TSideBar(
          height: 140,
          value: value,
          children: buildItems(count: count),
          onChanged: (_) {},
        ),
      );

      await tester.pumpWidget(sideBar(0));
      await tester.pumpWidget(sideBar(175));
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      expect(position.isScrollingNotifier.value, isTrue);

      await tester.pumpWidget(sideBar(0, count: 12));
      await tester.pumpAndSettle();

      expect(find.text('选项1'), findsOneWidget);
    });

    for (final replaceList in [false, true]) {
      testWidgets('父组件普通重建后仍滚到远处选中项，复制列表=$replaceList', (tester) async {
        var items = List.generate(
          200,
          (index) => TSideBarItem(
            value: index,
            label: '选项${index + 1}',
            icon: index >= 30 ? TIcons.add : null,
          ),
        );
        var value = 0;
        late StateSetter rebuild;
        await tester.pumpWidget(
          wrapWithTheme(
            StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                return TSideBar(
                  height: 140,
                  value: value,
                  children: items,
                  onChanged: (_) {},
                );
              },
            ),
            sideBarTheme: const TSideBarThemeData(
              contentPadding: EdgeInsets.all(8),
              textStyle: TextStyle(fontSize: 8, height: 1),
            ),
          ),
        );
        final position = tester
            .state<ScrollableState>(find.byType(Scrollable))
            .position;

        rebuild(() => value = 175);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        expect(position.isScrollingNotifier.value, isTrue);
        expect(find.text('选项176').hitTestable(), findsNothing);

        rebuild(() {
          if (replaceList) {
            items = items.toList();
          }
        });
        await tester.pump();
        await tester.pumpAndSettle(const Duration(milliseconds: 16));

        expect(find.text('选项176').hitTestable(), findsOneWidget);
      });
    }

    for (final selection in [0, 175]) {
      testWidgets('用户拖动期间更新选中项 $selection 不会中断手势', (tester) async {
        final items = buildItems(count: 200);
        Widget sideBar(int value) => wrapWithTheme(
          TSideBar(
            height: 140,
            value: value,
            children: items,
            onChanged: (_) {},
          ),
        );

        await tester.pumpWidget(sideBar(1));
        final scrollable = find.byType(Scrollable);
        final position = tester.state<ScrollableState>(scrollable).position;
        position.jumpTo(30);
        await tester.pumpAndSettle();

        final start = tester.getTopLeft(scrollable) + const Offset(50, 25);
        final drag = await tester.startGesture(start);
        await drag.moveBy(const Offset(0, 28));
        await tester.pump();
        await drag.moveBy(const Offset(0, 65));
        await tester.pump();
        expect(position.pixels, 0);
        expect(position.isScrollingNotifier.value, isTrue);

        await tester.pumpWidget(sideBar(selection));
        await tester.pump(const Duration(milliseconds: 16));
        expect(position.pixels, 0);
        expect(position.isScrollingNotifier.value, isTrue);

        await drag.moveBy(const Offset(0, -50));
        await tester.pump();
        expect(position.pixels, greaterThan(20));
        await drag.up();
        await tester.pumpAndSettle();
        if (selection == 175) {
          expect(find.text('选项176').hitTestable(), findsNothing);
        }
      });
    }

    testWidgets('手指按住侧边栏后旧自动滚动不再继续', (tester) async {
      final items = buildItems(count: 200);
      Widget sideBar(int value) => wrapWithTheme(
        TSideBar(height: 140, value: value, children: items, onChanged: (_) {}),
      );

      await tester.pumpWidget(sideBar(0));
      await tester.pumpWidget(sideBar(175));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 8));

      final scrollable = find.byType(Scrollable);
      final position = tester.state<ScrollableState>(scrollable).position;
      final offsetAtTouch = position.pixels;
      expect(offsetAtTouch, greaterThan(0));
      expect(position.isScrollingNotifier.value, isTrue);

      final start = tester.getTopLeft(scrollable) + const Offset(50, 25);
      final drag = await tester.startGesture(start);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 32));
      expect(position.pixels, closeTo(offsetAtTouch, 0.1));

      await drag.moveBy(const Offset(0, -40));
      await drag.moveBy(const Offset(0, -40));
      await tester.pump();
      expect(position.pixels, greaterThan(offsetAtTouch));
      await drag.up();
      await tester.pumpAndSettle();
    });

    testWidgets('已构建选项发起的旧定位动画也会被新选择取消', (tester) async {
      final items = buildItems(count: 20);
      Widget sideBar(int value) => wrapWithTheme(
        TSideBar(height: 140, value: value, children: items, onChanged: (_) {}),
      );

      await tester.pumpWidget(sideBar(0));
      expect(find.text('选项3'), findsOneWidget);
      await tester.pumpWidget(sideBar(2));
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      expect(position.pixels, 0);
      expect(position.isScrollingNotifier.value, isTrue);

      await tester.pumpWidget(sideBar(0));
      await tester.pumpAndSettle();
      expect(position.pixels, 0);
      expect(find.text('选项1').hitTestable(), findsOneWidget);
    });
  });
}
