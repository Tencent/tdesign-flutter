import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/src/components/badge/t_badge_fallback.dart';
import 'package:tdesign_flutter/src/components/badge/t_badge_internal.dart';
import 'package:tdesign_flutter/src/components/badge/t_badge_resolved_style.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

void main() {
  _bubbleComponentTokenTests();
  final token = TThemeData.defaultData();

  ThemeData fullTheme({TBadgeThemeData? badgeTheme}) {
    final theme = TThemeBuilder.light(token);
    return badgeTheme == null ? theme : theme.mergeExtension(badgeTheme);
  }

  ThemeData bareTokenTheme() => ThemeData(
    extensions: <ThemeExtension<dynamic>>[token, const TBadgeThemeData()],
  );

  Widget app(
    Widget child, {
    ThemeData? theme,
    TBadgeThemeData? localBadgeTheme,
  }) {
    final rootTheme = theme ?? fullTheme();
    final content = localBadgeTheme == null
        ? child
        : Theme(data: rootTheme.mergeExtension(localBadgeTheme), child: child);
    return MaterialApp(
      theme: rootTheme,
      home: Scaffold(body: Center(child: content)),
    );
  }

  Badge badgeOf(WidgetTester tester) =>
      tester.widget<Badge>(find.byType(Badge));

  group('配置适配', () {
    test('预设配置与完全自定义配置互斥', () {
      const preset = TBadgeConfig(label: '8');
      const custom = TBadgeConfig.custom(
        badge: SizedBox.square(dimension: 12),
        alignment: AlignmentDirectional.bottomEnd,
        offset: Offset(2, 3),
      );

      expect(preset.variant, TBadgeVariant.circle);
      expect(preset.badge, isNull);
      expect(preset.isCustom, isFalse);
      expect(custom.label, isNull);
      expect(custom.badge, isNotNull);
      expect(custom.isCustom, isTrue);
      expect(custom.alignment, AlignmentDirectional.bottomEnd);
      expect(custom.offset, const Offset(2, 3));
    });

    testWidgets('内部预设适配器透传配置、点击与组合组件默认定位', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          TBadgeFromConfig(
            config: const TBadgeConfig(
              label: '8',
              size: TBadgeSize.large,
              border: true,
              showZero: false,
            ),
            fallbackAlignment: AlignmentDirectional.bottomEnd,
            fallbackOffset: const Offset(2, 3),
            onTap: () => taps++,
            child: const Text('消息'),
          ),
        ),
      );

      final badge = tester.widget<TBadge>(find.byType(TBadge));
      expect(badge.label, '8');
      expect(badge.size, TBadgeSize.large);
      expect(badge.border, isTrue);
      expect(badge.showZero, isFalse);
      expect(badgeOf(tester).alignment, AlignmentDirectional.bottomEnd);
      expect(badgeOf(tester).offset, const Offset(2, 3));

      await tester.tap(find.byType(TBadge));
      expect(taps, 1);
    });

    testWidgets('内部自定义适配器只替换徽标本体并保留锚点', (tester) async {
      const anchorKey = Key('adapter-anchor');
      const badgeKey = Key('adapter-custom-badge');
      await tester.pumpWidget(
        app(
          const TBadgeFromConfig(
            config: TBadgeConfig.custom(
              badge: SizedBox.square(key: badgeKey, dimension: 10),
              alignment: AlignmentDirectional.bottomStart,
              offset: Offset(-2, 4),
            ),
            child: SizedBox.square(key: anchorKey, dimension: 40),
          ),
        ),
      );

      final badge = tester.widget<TBadge>(find.byType(TBadge));
      expect(badge.badge, isNotNull);
      expect(badge.child, isNotNull);
      expect(
        tester.getCenter(find.byKey(badgeKey)),
        tester.getBottomLeft(find.byKey(anchorKey)) + const Offset(-2, 4),
      );
    });

    test('组合组件默认定位仅在值变化时通知依赖者', () {
      const oldFallback = TBadgeFallback(
        alignment: AlignmentDirectional.topStart,
        offset: Offset(1, 2),
        child: SizedBox(),
      );
      const sameFallback = TBadgeFallback(
        alignment: AlignmentDirectional.topStart,
        offset: Offset(1, 2),
        child: SizedBox(),
      );
      const changedFallback = TBadgeFallback(
        alignment: AlignmentDirectional.bottomEnd,
        offset: Offset(3, 4),
        child: SizedBox(),
      );

      expect(sameFallback.updateShouldNotify(oldFallback), isFalse);
      expect(changedFallback.updateShouldNotify(oldFallback), isTrue);
    });

    testWidgets('共享样式解析器按真实文字宽度计算徽标尺寸', (tester) async {
      late Size shortLabelSize;
      late Size longLabelSize;
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) {
              final style = TBadgeResolvedStyle.resolve(context, large: false);
              shortLabelSize = style.measureLabel(context, '8');
              longLabelSize = style.measureLabel(context, '999+');
              return const SizedBox();
            },
          ),
        ),
      );

      expect(shortLabelSize.height, 16);
      expect(shortLabelSize.width, greaterThanOrEqualTo(16));
      expect(longLabelSize.height, 16);
      expect(longLabelSize.width, greaterThan(shortLabelSize.width));
    });
  });

  group('数量与可见性', () {
    testWidgets('显示普通数量并保留 child', (tester) async {
      await tester.pumpWidget(
        app(const TBadge(label: '8', child: Text('Inbox'))),
      );

      expect(find.text('8'), findsOneWidget);
      expect(find.text('Inbox'), findsOneWidget);
    });

    testWidgets('label 原样展示数字', (tester) async {
      await tester.pumpWidget(app(const TBadge(label: '99')));

      expect(find.text('99'), findsOneWidget);
      expect(find.text('99+'), findsNothing);
    });

    testWidgets('label 支持 99+ 等自定义文本', (tester) async {
      await tester.pumpWidget(app(const TBadge(label: '99+')));

      expect(find.text('99+'), findsOneWidget);
      expect(find.text('120'), findsNothing);
    });

    testWidgets('label 更新后同步展示', (tester) async {
      await tester.pumpWidget(app(const TBadge(label: '8')));
      expect(find.text('8'), findsOneWidget);

      await tester.pumpWidget(app(const TBadge(label: '10')));
      expect(find.text('8'), findsNothing);
      expect(find.text('10'), findsOneWidget);
    });

    testWidgets('showZero 控制零值，隐藏时仍保留 child', (tester) async {
      const childKey = Key('badge-child');
      await tester.pumpWidget(
        app(
          const TBadge(
            label: '0',
            showZero: false,
            child: SizedBox(key: childKey, width: 24, height: 20),
          ),
        ),
      );

      expect(badgeOf(tester).isLabelVisible, isFalse);
      expect(find.text('0'), findsNothing);
      expect(tester.getSize(find.byKey(childKey)), const Size(24, 20));

      await tester.pumpWidget(app(const TBadge(label: '0')));
      expect(badgeOf(tester).isLabelVisible, isTrue);
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('dot 忽略 showZero 并始终不创建文字标签', (tester) async {
      await tester.pumpWidget(
        app(
          const TBadge(label: '0', variant: TBadgeVariant.dot, showZero: false),
        ),
      );

      final badge = badgeOf(tester);
      expect(badge.label, isNull);
      expect(badge.isLabelVisible, isTrue);
      expect(find.text('0'), findsNothing);
    });

    testWidgets('label 支持任意短文本和空值隐藏', (tester) async {
      expect(const TBadge(label: 'NEW').label, 'NEW');

      await tester.pumpWidget(app(const TBadge(label: null)));
      expect(badgeOf(tester).isLabelVisible, isFalse);
    });
  });

  group('布局与形态', () {
    testWidgets('文字标签使用 10/16 Mark Token 并在 16px 行盒内居中', (tester) async {
      await tester.pumpWidget(app(const TBadge(label: '8')));

      final labelFinder = find.text('8');
      final label = tester.widget<Text>(labelFinder);
      expect(label.style?.fontSize, token.fontMarkExtraSmall?.size);
      expect(label.style?.height, token.fontMarkExtraSmall?.height);
      expect(label.style?.fontWeight, token.fontMarkExtraSmall?.fontWeight);
      expect(label.style?.leadingDistribution, TextLeadingDistribution.even);
      expect(tester.getSize(find.byType(Badge)).height, 16);
      expect(
        badgeOf(tester).padding,
        const EdgeInsets.symmetric(horizontal: 4),
      );
    });

    testWidgets('显式 leadingDistribution 保持组件 Theme 配置', (tester) async {
      const textStyle = TextStyle(
        fontSize: 11,
        height: 1.4,
        leadingDistribution: TextLeadingDistribution.proportional,
      );
      await tester.pumpWidget(
        app(
          const TBadge(label: '12'),
          localBadgeTheme: const TBadgeThemeData(textStyle: textStyle),
        ),
      );

      final label = tester.widget<Text>(find.text('12'));
      expect(badgeOf(tester).textStyle?.fontSize, textStyle.fontSize);
      expect(badgeOf(tester).textStyle?.height, textStyle.height);
      expect(
        badgeOf(tester).textStyle?.color,
        TThemeData.defaultData().textColorAnti,
      );
      expect(
        label.style?.leadingDistribution,
        TextLeadingDistribution.proportional,
      );
    });

    testWidgets('单字符与多字符标签在文本缩放后保持视觉居中', (tester) async {
      const key8 = Key('badge-8');
      const key12 = Key('badge-12');
      const key99Plus = Key('badge-99-plus');
      await tester.pumpWidget(
        app(
          const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TBadge(key: key8, label: '8'),
                SizedBox(width: 8),
                TBadge(key: key12, label: '12'),
                SizedBox(width: 8),
                TBadge(key: key99Plus, label: '99+'),
              ],
            ),
          ),
        ),
      );

      for (final (key, text) in [
        (key8, '8'),
        (key12, '12'),
        (key99Plus, '99+'),
      ]) {
        final badge = find.byKey(key);
        final label = find.descendant(of: badge, matching: find.text(text));
        expect(
          (tester.getCenter(label).dy - tester.getCenter(badge).dy).abs(),
          lessThan(0.01),
        );
      }
    });

    testWidgets('无 child 时 circle 是 16px 独立圆形徽标', (tester) async {
      await tester.pumpWidget(app(const TBadge(label: '8')));

      final size = tester.getSize(find.byType(Badge));
      expect(size, const Size.square(16));
    });

    testWidgets('组合字符按单个可见字符使用圆形徽标', (tester) async {
      await tester.pumpWidget(app(const TBadge(label: 'e\u0301')));

      expect(tester.getSize(find.byType(Badge)), const Size.square(16));
    });

    testWidgets('无 child 时 dot 使用圆点尺寸而非占位尺寸', (tester) async {
      await tester.pumpWidget(app(const TBadge(variant: TBadgeVariant.dot)));

      expect(tester.getSize(find.byType(Badge)), const Size(8, 8));
    });

    testWidgets('有 child 时 dot 仍使用 8px 圆点尺寸', (tester) async {
      await tester.pumpWidget(
        app(
          const TBadge(
            variant: TBadgeVariant.dot,
            child: SizedBox(width: 24, height: 24),
          ),
        ),
      );

      expect(badgeOf(tester).smallSize, 8);
      expect(tester.getSize(find.byType(TBadge)), const Size(24, 24));
    });

    testWidgets('无 child 且隐藏时收敛为零尺寸', (tester) async {
      await tester.pumpWidget(app(const TBadge(showZero: false)));

      expect(tester.getSize(find.byType(Badge)), Size.zero);
    });

    testWidgets('large 使用 fontMarkSmall 与 20px 行盒', (tester) async {
      await tester.pumpWidget(
        app(const TBadge(label: '8', size: TBadgeSize.large)),
      );

      expect(badgeOf(tester).largeSize, 20);
      expect(tester.getSize(find.byType(Badge)).height, 20);
      final label = tester.widget<Text>(find.text('8'));
      expect(label.style?.fontSize, token.fontMarkSmall?.size);
      expect(label.style?.height, token.fontMarkSmall?.height);
      expect(
        badgeOf(tester).padding,
        const EdgeInsets.symmetric(horizontal: 6),
      );
    });

    testWidgets('实例 offset 不受 Material BadgeTheme 影响', (tester) async {
      await tester.pumpWidget(
        app(
          const TBadge(label: '8', offset: Offset(7, 9)),
          theme: fullTheme().copyWith(
            badgeTheme: const BadgeThemeData(offset: Offset(1, 2)),
          ),
        ),
      );

      expect(badgeOf(tester).offset, const Offset(7, 9));
    });

    testWidgets('普通右上角徽标中心默认与内容顶部和右侧对齐', (tester) async {
      const childKey = Key('badge-child');
      await tester.pumpWidget(
        app(
          const TBadge(
            label: '8',
            child: SizedBox.square(key: childKey, dimension: 40),
          ),
        ),
      );

      final badgeContainer = find.descendant(
        of: find.byType(Badge),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Container && widget.decoration is ShapeDecoration,
        ),
      );
      final badgeCenter = tester.getCenter(badgeContainer);
      final childTopRight = tester.getTopRight(find.byKey(childKey));
      expect(badgeCenter, childTopRight);
    });

    testWidgets('完全自定义徽标默认以中心锚定 child 右上角', (tester) async {
      const childKey = Key('custom-badge-child');
      const badgeKey = Key('custom-badge');
      await tester.pumpWidget(
        app(
          const TBadge.custom(
            badge: SizedBox.square(key: badgeKey, dimension: 12),
            child: SizedBox.square(key: childKey, dimension: 48),
          ),
        ),
      );

      expect(
        tester.getCenter(find.byKey(badgeKey)),
        tester.getTopRight(find.byKey(childKey)),
      );
    });

    testWidgets('多字符徽标可超出窄 child 宽度完整渲染', (tester) async {
      await tester.pumpWidget(
        app(const TBadge(label: '999+', child: SizedBox.square(dimension: 8))),
      );

      expect(tester.getSize(find.text('999+')).width, greaterThan(8));
      expect(tester.takeException(), isNull);
    });

    testWidgets('完全自定义徽标允许 offset 覆盖默认位置', (tester) async {
      const childKey = Key('offset-child');
      const badgeKey = Key('offset-badge');
      await tester.pumpWidget(
        app(
          const TBadge.custom(
            badge: SizedBox.square(key: badgeKey, dimension: 12),
            offset: Offset(3, 4),
            child: SizedBox.square(key: childKey, dimension: 48),
          ),
        ),
      );

      expect(
        tester.getCenter(find.byKey(badgeKey)),
        tester.getTopRight(find.byKey(childKey)) + const Offset(3, 4),
      );
    });

    for (final dark in [false, true]) {
      testWidgets('square 使用设计3px圆角并仅响应small刻度 dark=$dark', (tester) async {
        final defaults = TThemeData.defaultData();
        final tokens = ValueNotifier(dark ? defaults.dark! : defaults);
        const key = ValueKey('design-square');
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
                  child: TBadge(
                    key: key,
                    label: '8',
                    variant: TBadgeVariant.square,
                  ),
                ),
              ),
            ),
          ),
        );
        BorderRadiusGeometry? radius() =>
            (tester
                        .widget<DecoratedBox>(
                          find.descendant(
                            of: find.byKey(key),
                            matching: find.byType(DecoratedBox),
                          ),
                        )
                        .decoration
                    as BoxDecoration)
                .borderRadius;
        expect(radius(), BorderRadius.circular(3));
        final original = tester.element(find.byKey(key));
        tokens.value = tokens.value.copyWith(
          radiusMap: {'radiusDefault': 17, 'radiusLarge': 23},
        );
        await tester.pumpAndSettle();
        expect(radius(), BorderRadius.circular(3));
        tokens.value = tokens.value.copyWith(radiusMap: {'radiusSmall': 11});
        await tester.pumpAndSettle();
        expect(radius(), BorderRadius.circular(11));
        expect(tester.element(find.byKey(key)), same(original));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        tokens.dispose();
      });
    }

    testWidgets('square 与 bubble 使用设计圆角且不经过 Material 胶囊裁剪', (tester) async {
      await tester.pumpWidget(
        app(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TBadge(label: '8', variant: TBadgeVariant.square),
              SizedBox(width: 8),
              TBadge(label: '领取积分', variant: TBadgeVariant.bubble),
            ],
          ),
        ),
      );

      expect(find.text('8'), findsOneWidget);
      expect(find.text('领取积分'), findsOneWidget);
      expect(find.byType(Badge), findsNothing);
      final decorations = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((widget) => widget.decoration)
          .whereType<BoxDecoration>();
      expect(
        decorations.map((decoration) => decoration.borderRadius),
        containsAll(<BorderRadius>[
          BorderRadius.circular(3),
          const BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
            bottomRight: Radius.circular(10),
            bottomLeft: Radius.circular(1),
          ),
        ]),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('square 保留设计水平内边距且单字符 border 仍为正圆', (tester) async {
      const squareKey = Key('square-padding');
      const circleKey = Key('border-circle');
      await tester.pumpWidget(
        app(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TBadge(
                key: squareKey,
                label: '88',
                variant: TBadgeVariant.square,
              ),
              SizedBox(width: 8),
              TBadge(key: circleKey, label: '8', border: true),
            ],
          ),
        ),
      );

      expect(tester.getSize(find.byKey(squareKey)).width, greaterThan(16));
      expect(tester.getSize(find.byKey(circleKey)), const Size.square(16));
    });

    testWidgets('square 与 bubble 在宽松父约束下仍按内容收缩', (tester) async {
      const squareKey = Key('loose-square');
      const bubbleKey = Key('loose-bubble');
      await tester.pumpWidget(
        app(
          const SizedBox(
            width: 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  child: TBadge(
                    key: squareKey,
                    label: '8',
                    variant: TBadgeVariant.square,
                  ),
                ),
                Align(
                  child: TBadge(
                    key: bubbleKey,
                    label: 'NEW',
                    variant: TBadgeVariant.bubble,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byKey(squareKey)), const Size.square(16));
      expect(tester.getSize(find.byKey(bubbleKey)).height, 16);
      expect(tester.getSize(find.byKey(bubbleKey)).width, lessThan(200));
    });

    testWidgets('左右 ribbon 与 triangle 贴合 child 且不溢出', (tester) async {
      await tester.pumpWidget(
        app(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TBadge(
                label: 'NEW',
                variant: TBadgeVariant.ribbonLeft,
                child: SizedBox(width: 120, height: 48),
              ),
              TBadge(
                label: 'NEW',
                variant: TBadgeVariant.ribbonRight,
                child: SizedBox(width: 120, height: 48),
              ),
              TBadge(
                label: 'NEW',
                variant: TBadgeVariant.triangleLeft,
                child: SizedBox(width: 120, height: 48),
              ),
              TBadge(
                label: 'NEW',
                variant: TBadgeVariant.triangleRight,
                child: SizedBox(width: 120, height: 48),
              ),
            ],
          ),
        ),
      );

      expect(find.text('NEW'), findsNWidgets(4));
      expect(find.byType(CustomPaint), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('全部形态在 1.0、1.5、2.0 文本缩放下保持锚定尺寸', (tester) async {
      for (final scale in [1.0, 1.5, 2.0]) {
        await tester.pumpWidget(
          app(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: Wrap(
                children: [
                  for (final variant in TBadgeVariant.values)
                    TBadge(
                      label: 'NEW',
                      variant: variant,
                      child: const SizedBox.square(dimension: 48),
                    ),
                ],
              ),
            ),
          ),
        );

        expect(find.byType(TBadge), findsNWidgets(TBadgeVariant.values.length));
        for (final badge in find.byType(TBadge).evaluate()) {
          expect(
            tester.getSize(find.byWidget(badge.widget)),
            const Size(48, 48),
          );
        }
        expect(tester.takeException(), isNull, reason: 'text scale $scale');
      }
    });

    testWidgets('corner 的 left/right 是物理方位且不受 RTL 翻转', (tester) async {
      const leftKey = Key('rtl-left-corner');
      const rightKey = Key('rtl-right-corner');
      await tester.pumpWidget(
        app(
          const Directionality(
            textDirection: TextDirection.rtl,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TBadge(
                  key: leftKey,
                  label: 'L',
                  variant: TBadgeVariant.ribbonLeft,
                  child: SizedBox(width: 96, height: 48),
                ),
                SizedBox(width: 16),
                TBadge(
                  key: rightKey,
                  label: 'R',
                  variant: TBadgeVariant.ribbonRight,
                  child: SizedBox(width: 96, height: 48),
                ),
              ],
            ),
          ),
        ),
      );

      double relativeCornerX(Key key) {
        final badge = find.byKey(key);
        final paint = find.descendant(
          of: badge,
          matching: find.byType(CustomPaint),
        );
        return tester.getCenter(paint).dx - tester.getTopLeft(badge).dx;
      }

      expect(relativeCornerX(leftKey), lessThan(48));
      expect(relativeCornerX(rightKey), greaterThan(48));
    });

    testWidgets('corner 遵循 showZero 并在隐藏时保留 child', (tester) async {
      const childKey = Key('hidden-corner-child');
      await tester.pumpWidget(
        app(
          const TBadge(
            label: '0',
            showZero: false,
            variant: TBadgeVariant.triangleRight,
            child: SizedBox(key: childKey, width: 96, height: 48),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(TBadge),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
      expect(find.text('0'), findsNothing);
      expect(tester.getSize(find.byKey(childKey)), const Size(96, 48));
    });

    testWidgets('corner 支持描边、点击与等值 painter 更新', (tester) async {
      var taps = 0;
      Widget borderedCorner() => app(
        TBadge(
          label: 'NEW',
          variant: TBadgeVariant.ribbonRight,
          border: true,
          onTap: () => taps++,
          child: const SizedBox(width: 96, height: 48),
        ),
      );

      await tester.pumpWidget(borderedCorner());
      await tester.tap(find.byType(TBadge));
      expect(taps, 1);

      // 以等值的新 delegate 更新，覆盖 shouldRepaint 的完整比较链。
      await tester.pumpWidget(borderedCorner());
      expect(tester.takeException(), isNull);
    });

    testWidgets('alignment 和 offset 改变实际徽标位置', (tester) async {
      const topEndKey = Key('top-end');
      const bottomStartKey = Key('bottom-start');
      const offsetKey = Key('bottom-start-offset');
      await tester.pumpWidget(
        app(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TBadge(
                key: topEndKey,
                label: '8',
                alignment: AlignmentDirectional.topEnd,
                offset: Offset.zero,
                child: SizedBox.square(dimension: 40),
              ),
              SizedBox(width: 32),
              TBadge(
                key: bottomStartKey,
                label: '8',
                alignment: AlignmentDirectional.bottomStart,
                offset: Offset.zero,
                child: SizedBox.square(dimension: 40),
              ),
              SizedBox(width: 32),
              TBadge(
                key: offsetKey,
                label: '8',
                alignment: AlignmentDirectional.bottomStart,
                offset: Offset(3, 4),
                child: SizedBox.square(dimension: 40),
              ),
            ],
          ),
        ),
      );

      Offset relativeLabelCenter(Key badgeKey) {
        final badgeFinder = find.byKey(badgeKey);
        final labelFinder = find.descendant(
          of: badgeFinder,
          matching: find.text('8'),
        );
        return tester.getCenter(labelFinder) - tester.getTopLeft(badgeFinder);
      }

      final topEnd = relativeLabelCenter(topEndKey);
      final bottomStart = relativeLabelCenter(bottomStartKey);
      final withOffset = relativeLabelCenter(offsetKey);

      expect(topEnd.dx, greaterThan(bottomStart.dx));
      expect(topEnd.dy, lessThan(bottomStart.dy));
      expect(withOffset - bottomStart, const Offset(3, 4));
    });

    testWidgets('相同尺寸的标准与自定义 child 使用一致的徽标位置', (tester) async {
      const standardKey = Key('standard-badge');
      const customKey = Key('custom-badge');
      await tester.pumpWidget(
        app(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TBadge(
                key: standardKey,
                label: '8',
                child: SizedBox.square(dimension: 40),
              ),
              SizedBox(width: 32),
              TBadge(
                key: customKey,
                label: '8',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: Colors.blue),
                  child: SizedBox.square(dimension: 40),
                ),
              ),
            ],
          ),
        ),
      );

      Offset relativeLabelPosition(Key badgeKey) {
        final badgeFinder = find.byKey(badgeKey);
        final labelFinder = find.descendant(
          of: badgeFinder,
          matching: find.text('8'),
        );
        return tester.getTopLeft(labelFinder) - tester.getTopLeft(badgeFinder);
      }

      expect(
        relativeLabelPosition(customKey),
        relativeLabelPosition(standardKey),
      );
    });

    testWidgets('border 不引入双层 padding 或改变徽标尺寸', (tester) async {
      const plainKey = Key('plain');
      const borderedKey = Key('bordered');
      await tester.pumpWidget(
        app(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TBadge(key: plainKey, label: '88'),
              SizedBox(width: 20),
              TBadge(key: borderedKey, label: '88', border: true),
            ],
          ),
        ),
      );

      expect(
        tester.getSize(find.byKey(borderedKey)),
        tester.getSize(find.byKey(plainKey)),
      );
    });

    testWidgets('dot 开启 border 后仍保持可见和圆点尺寸', (tester) async {
      await tester.pumpWidget(
        app(const TBadge(variant: TBadgeVariant.dot, border: true)),
      );

      expect(tester.getSize(find.byType(Badge)), const Size(8, 8));
      final decorations = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((box) => box.decoration)
          .whereType<BoxDecoration>();
      expect(
        decorations.any((decoration) => decoration.border != null),
        isTrue,
      );
    });
  });

  group('主题解析', () {
    testWidgets('TThemeBuilder 不投影 smallSize 且 TBadge 使用 8px Dot', (
      tester,
    ) async {
      final theme = TThemeBuilder.light(TThemeData.defaultData());
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: Row(
              children: [
                Badge(),
                TBadge(variant: TBadgeVariant.dot),
              ],
            ),
          ),
        ),
      );

      expect(theme.badgeTheme.smallSize, isNull);
      expect(tester.getSize(find.byType(Badge).first), const Size.square(6));
      expect(tester.getSize(find.byType(Badge).last), const Size.square(8));
    });

    testWidgets('完整 TDesign Theme 映射默认视觉 token', (tester) async {
      await tester.pumpWidget(app(const TBadge(label: '8')));

      final badge = badgeOf(tester);
      expect(badge.backgroundColor, token.errorColor);
      expect(badge.textColor, token.textColorAnti);
      expect(badge.largeSize, 16);
      expect(badge.smallSize, 8);
      expect(badge.padding, const EdgeInsets.symmetric(horizontal: 4));
      expect(badge.textStyle?.fontSize, token.fontMarkExtraSmall?.size);
      expect(badge.textStyle?.height, token.fontMarkExtraSmall?.height);
      expect(badge.textStyle?.letterSpacing, 0);
    });

    testWidgets('iOS 本地化 TextTheme 不覆盖 Badge Mark Token', (tester) async {
      final baseTheme = TThemeBuilder.light(
        token,
      ).copyWith(platform: TargetPlatform.iOS);
      final theme = ThemeData.localize(
        baseTheme,
        Typography.material2021(platform: TargetPlatform.iOS).dense,
      );
      await tester.pumpWidget(app(const TBadge(label: '16'), theme: theme));

      final badge = badgeOf(tester);
      final label = find.text('16');
      expect(badge.textStyle?.fontSize, token.fontMarkExtraSmall?.size);
      expect(badge.textStyle?.height, token.fontMarkExtraSmall?.height);
      expect(
        tester.getCenter(label).dy,
        tester.getCenter(find.byType(Badge)).dy,
      );
      expect(tester.getSize(find.byType(Badge)).height, 16);
    });

    testWidgets('iOS Material TextTheme 不覆盖 Badge Mark Token', (tester) async {
      const labelStyle = TextStyle(fontSize: 15, height: 1.1);
      final baseTheme = TThemeBuilder.light(
        token,
      ).copyWith(platform: TargetPlatform.iOS);
      final explicitTheme = baseTheme.copyWith(
        textTheme: baseTheme.textTheme.copyWith(labelSmall: labelStyle),
      );
      final theme = ThemeData.localize(
        explicitTheme,
        Typography.material2021(platform: TargetPlatform.iOS).dense,
      );
      await tester.pumpWidget(app(const TBadge(label: '16'), theme: theme));

      expect(
        badgeOf(tester).textStyle?.fontSize,
        token.fontMarkExtraSmall?.size,
      );
      expect(
        badgeOf(tester).textStyle?.height,
        token.fontMarkExtraSmall?.height,
      );
    });

    testWidgets('裸 TThemeData 仍兜底颜色和基础尺寸', (tester) async {
      await tester.pumpWidget(
        app(const TBadge(label: '8'), theme: bareTokenTheme()),
      );

      final badge = badgeOf(tester);
      expect(badge.backgroundColor, token.errorColor);
      expect(badge.textColor, token.textColorAnti);
      expect(badge.largeSize, 16);
      expect(badge.smallSize, 8);
      expect(badge.padding, const EdgeInsets.symmetric(horizontal: 4));
    });

    testWidgets('TBadgeThemeData 控制可复用视觉，定位由实例控制', (tester) async {
      const badgeTheme = TBadgeThemeData(
        backgroundColor: Colors.green,
        dotSize: 8,
        labelHeight: 20,
        textStyle: TextStyle(fontSize: 13, height: 1.2, color: Colors.yellow),
        padding: EdgeInsets.symmetric(horizontal: 7),
      );
      await tester.pumpWidget(
        app(
          const TBadge(
            label: '8',
            alignment: AlignmentDirectional.bottomEnd,
            offset: Offset(2, 3),
            child: SizedBox(width: 24, height: 24),
          ),
          theme: fullTheme(badgeTheme: badgeTheme),
        ),
      );

      final badge = badgeOf(tester);
      expect(badge.backgroundColor, Colors.green);
      expect(badge.textColor, Colors.yellow);
      expect(badge.smallSize, badgeTheme.dotSize);
      expect(badge.largeSize, badgeTheme.labelHeight);
      expect(badge.textStyle?.fontSize, badgeTheme.textStyle?.fontSize);
      expect(badge.textStyle?.height, badgeTheme.textStyle?.height);
      expect(badge.textStyle?.color, badgeTheme.textStyle?.color);
      expect(badge.padding, badgeTheme.padding);
      expect(badge.alignment, AlignmentDirectional.bottomEnd);
      expect(badge.offset, const Offset(2, 3));
    });

    testWidgets('TThemeBuilder 投影不覆盖 TBadge 两档尺寸 token', (tester) async {
      await tester.pumpWidget(
        app(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TBadge(label: '8'),
              TBadge(label: '8', size: TBadgeSize.large),
            ],
          ),
        ),
      );

      final badges = tester.widgetList<Badge>(find.byType(Badge)).toList();
      expect(badges[0].largeSize, 16);
      expect(badges[0].padding, const EdgeInsets.symmetric(horizontal: 4));
      expect(badges[0].textStyle?.fontSize, token.fontMarkExtraSmall?.size);
      expect(badges[1].largeSize, 20);
      expect(badges[1].padding, const EdgeInsets.symmetric(horizontal: 6));
      expect(badges[1].textStyle?.fontSize, token.fontMarkSmall?.size);
    });

    testWidgets('large 使用显式组件 Theme 尺寸和字体', (tester) async {
      final baseTheme = fullTheme();
      const explicitBadgeTheme = TBadgeThemeData(
        textStyle: TextStyle(fontSize: 12),
        padding: EdgeInsets.symmetric(horizontal: 4),
        labelHeight: 24,
      );
      await tester.pumpWidget(
        app(
          const TBadge(label: '8', size: TBadgeSize.large),
          theme: baseTheme.mergeExtension(explicitBadgeTheme),
        ),
      );

      final badge = badgeOf(tester);
      expect(badge.largeSize, 24);
      expect(badge.textStyle?.fontSize, explicitBadgeTheme.textStyle?.fontSize);
      expect(badge.textStyle?.color, token.textColorAnti);
      expect(badge.padding, explicitBadgeTheme.padding);
    });

    testWidgets('局部组件 Theme 替换全局组件 Theme，未配置字段回退 Token', (tester) async {
      const globalTheme = TBadgeThemeData(
        backgroundColor: Colors.red,
        dotSize: 7,
        labelHeight: 18,
        textStyle: TextStyle(fontSize: 12),
        padding: EdgeInsets.symmetric(horizontal: 5),
      );
      await tester.pumpWidget(
        app(
          const TBadge(label: '8', child: SizedBox(width: 24, height: 24)),
          theme: fullTheme(badgeTheme: globalTheme),
          localBadgeTheme: const TBadgeThemeData(
            backgroundColor: Colors.green,
            labelHeight: 22,
          ),
        ),
      );

      final badge = badgeOf(tester);
      expect(badge.backgroundColor, Colors.green);
      expect(badge.largeSize, 22);
      expect(badge.textColor, token.textColorAnti);
      expect(badge.smallSize, 8);
      expect(badge.textStyle?.fontSize, token.fontMarkExtraSmall?.size);
      expect(badge.padding, const EdgeInsets.symmetric(horizontal: 4));
      expect(badge.alignment, AlignmentDirectional.topEnd);
      expect(badge.offset, Offset.zero);
    });

    testWidgets('Flutter TextTheme 不覆盖 Badge Token 字体', (tester) async {
      const labelStyle = TextStyle(fontSize: 15, height: 1.1);
      final theme = bareTokenTheme().copyWith(
        textTheme: const TextTheme(labelSmall: labelStyle),
      );
      await tester.pumpWidget(app(const TBadge(label: '8'), theme: theme));

      expect(
        badgeOf(tester).textStyle?.fontSize,
        token.fontMarkExtraSmall?.size,
      );
      expect(
        badgeOf(tester).textStyle?.height,
        token.fontMarkExtraSmall?.height,
      );
    });

    testWidgets('TBadgeThemeData 统一控制描边和内容色', (tester) async {
      const extension = TBadgeThemeData(
        borderColor: Colors.green,
        borderWidth: 2,
        backgroundColor: Colors.orange,
        textStyle: TextStyle(color: Colors.black),
      );
      await tester.pumpWidget(
        app(
          const TBadge(label: '2', border: true),
          theme: fullTheme().mergeExtension(extension),
        ),
      );

      final decoration = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .singleWhere((decoration) => decoration.border != null);
      expect(decoration.color, Colors.orange);
      expect(decoration.border, Border.all(color: Colors.green, width: 2));
      expect(badgeOf(tester).textColor, Colors.black);
    });
  });

  group('交互与 ThemeExtension', () {
    testWidgets('onTap 是唯一交互开关', (tester) async {
      var taps = 0;
      await tester.pumpWidget(app(TBadge(label: '1', onTap: () => taps++)));

      await tester.tap(find.byType(TBadge));
      expect(taps, 1);
      expect(
        find.descendant(
          of: find.byType(TBadge),
          matching: find.byType(GestureDetector),
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(app(const TBadge(label: '1')));
      expect(
        find.descendant(
          of: find.byType(TBadge),
          matching: find.byType(GestureDetector),
        ),
        findsNothing,
      );
    });

    test('TBadgeThemeData copyWith 和 lerp 覆盖完整分支', () {
      const data = TBadgeThemeData(borderColor: Colors.red, borderWidth: 1);
      const defaults = TBadgeThemeData();
      const custom = TBadgeThemeData(borderColor: Colors.blue, borderWidth: 3);
      expect(data.copyWith(borderWidth: 2).borderWidth, 2);
      expect(data.copyWith().borderColor, Colors.red);
      expect(
        data.lerp(const TBadgeThemeData(borderWidth: 3), 0.5).borderWidth,
        2,
      );
      expect(
        data.lerp(custom, 0.5).borderColor,
        Color.lerp(Colors.red, Colors.blue, 0.5),
      );
      expect(defaults.lerp(custom, 0.25).borderColor, isNull);
      expect(defaults.lerp(custom, 0.25).borderWidth, 1.5);
      expect(defaults.lerp(custom, 0.75).borderColor, Colors.blue);
      expect(defaults.lerp(custom, 0.75).borderWidth, 2.5);
      expect(custom.lerp(defaults, 0.25).borderColor, Colors.blue);
      expect(custom.lerp(defaults, 0.75).borderColor, isNull);
      expect(defaults.lerp(const TBadgeThemeData(), 0.5).borderWidth, isNull);
      expect(data.lerp(null, 0.5), same(data));
    });

    testWidgets('主题插值后的实际描边保留 Token 回退与有效宽度', (tester) async {
      const defaults = TBadgeThemeData();
      const custom = TBadgeThemeData(borderColor: Colors.blue, borderWidth: 3);

      BoxBorder renderedBorder() => tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .singleWhere((decoration) => decoration.border != null)
          .border!;

      await tester.pumpWidget(
        app(
          const TBadge(label: '8', border: true),
          theme: bareTokenTheme().mergeExtension(defaults.lerp(custom, 0.25)),
        ),
      );
      expect(
        renderedBorder(),
        Border.all(color: token.bgColorContainer, width: 1.5),
      );

      await tester.pumpWidget(
        app(
          const TBadge(label: '8', border: true),
          theme: bareTokenTheme().mergeExtension(defaults.lerp(custom, 0.75)),
        ),
      );
      await tester.pumpAndSettle();
      expect(renderedBorder(), Border.all(color: Colors.blue, width: 2.5));
    });
  });
}

void _bubbleComponentTokenTests() {
  const custom = BorderRadiusDirectional.only(
    topStart: Radius.circular(14),
    topEnd: Radius.circular(12),
    bottomStart: Radius.circular(2),
    bottomEnd: Radius.circular(8),
  );
  const defaults = BorderRadius.only(
    topLeft: Radius.circular(10),
    topRight: Radius.circular(10),
    bottomRight: Radius.circular(10),
    bottomLeft: Radius.circular(1),
  );
  test(
    'bubble token copy, default endpoints and interrupted interpolation',
    () {
      const a = TBadgeThemeData();
      const b = TBadgeThemeData(bubbleBorderRadius: custom);
      expect(a.lerp(a, .5).bubbleBorderRadius, isNull);
      expect(
        b.copyWith(backgroundColor: Colors.blue).bubbleBorderRadius,
        custom,
      );
      expect(a.copyWith(bubbleBorderRadius: custom).bubbleBorderRadius, custom);
      for (final t in [0.0, .25, 1.0]) {
        final forward = a.lerp(b, t);
        final reverse = b.lerp(a, t);
        expect(
          forward.bubbleBorderRadius!.resolve(TextDirection.rtl),
          BorderRadiusGeometry.lerp(
            defaults,
            custom,
            t,
          )!.resolve(TextDirection.rtl),
        );
        expect(
          reverse.bubbleBorderRadius!.resolve(TextDirection.ltr),
          BorderRadiusGeometry.lerp(
            custom,
            defaults,
            t,
          )!.resolve(TextDirection.ltr),
        );
      }
      final mid = a.lerp(b, .5).copyWith(borderWidth: 2);
      expect(
        mid.lerp(a, .5).bubbleBorderRadius!.resolve(TextDirection.ltr),
        BorderRadiusGeometry.lerp(
          custom,
          defaults,
          .75,
        )!.resolve(TextDirection.ltr),
      );
    },
  );
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets(
        'bubble component radius $brightness $direction updates in place',
        (tester) async {
          Future<void> pump(
            TBadgeThemeData badgeTheme,
            TBadgeVariant variant,
          ) async {
            final token = TThemeData.defaultData().copyWith(
              radiusMap: {'radiusSmall': 7, 'radiusDefault': 40},
            );
            var theme = brightness == Brightness.light
                ? TThemeBuilder.light(token)
                : TThemeBuilder.dark(token);
            theme = theme.mergeExtension(badgeTheme);
            await tester.pumpWidget(
              MaterialApp(
                theme: theme,
                home: Directionality(
                  textDirection: direction,
                  child: Scaffold(
                    body: TBadge(
                      key: const ValueKey('bubble-token'),
                      variant: variant,
                      label: '5',
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
          }

          BorderRadiusGeometry radius() =>
              (tester
                          .widget<DecoratedBox>(
                            find
                                .descendant(
                                  of: find.byType(TBadge),
                                  matching: find.byType(DecoratedBox),
                                )
                                .first,
                          )
                          .decoration
                      as BoxDecoration)
                  .borderRadius!;
          await pump(const TBadgeThemeData(), TBadgeVariant.bubble);
          expect(radius(), defaults);
          final element = tester.element(find.byType(TBadge));
          await pump(
            const TBadgeThemeData(bubbleBorderRadius: custom),
            TBadgeVariant.bubble,
          );
          expect(tester.element(find.byType(TBadge)), same(element));
          expect(radius().resolve(direction), custom.resolve(direction));
          await pump(
            const TBadgeThemeData(bubbleBorderRadius: custom),
            TBadgeVariant.square,
          );
          expect(radius(), BorderRadius.circular(7));
          await pump(const TBadgeThemeData(), TBadgeVariant.bubble);
          expect(radius(), defaults);
        },
      );
    }
  }
}
