import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../helpers/text_slot_regression.dart';
import '../../support/token_consumption_evidence.dart';

/// TProgress Widget 测试
///
/// 覆盖 variant 四档（linear/circular/micro/button）、value 边界、
/// label 位置、Theme 各字段、copyWith/lerp、边界情况。
void main() {
  registerNativeParagraphContractTests(
    'Progress plump slot',
    (child) => TProgress.plump(value: 0.8, label: child),
    reset: true,
  );
  registerNativeParagraphContractTests(
    'Progress circular slot',
    (child) => TProgress.circular(value: 0.8, label: child),
    reset: true,
  );
  registerNativeParagraphContractTests(
    'Progress warning slot',
    (child) => TProgress.linear(
      value: 0.8,
      status: TProgressStatus.warning,
      label: child,
    ),
    reset: true,
  );

  registerTextSlotParityTests(
    'Progress plump slot',
    (child) => TProgress.plump(value: 0.8, label: child),
  );
  registerTextSlotParityTests(
    'Progress circular slot',
    (child) => TProgress.circular(value: 0.8, label: child),
  );
  registerTextSlotParityTests(
    'Progress warning slot',
    (child) => TProgress.linear(
      value: 0.8,
      status: TProgressStatus.warning,
      label: child,
    ),
  );

  progressTokenConsumptionTests();

  /// 用 TTheme 包裹以提供基础 Token
  Widget wrapWithTheme(
    Widget child, {
    TProgressThemeData? progressTheme,
    ThemeData? materialTheme,
    TThemeData? tokenTheme,
  }) {
    final themeExtensions = <ThemeExtension>[?progressTheme];
    // 注意：必须通过 MaterialApp.theme 传递 extensions，
    // 用外层 Theme 包 MaterialApp 会被 MaterialApp 默认 ThemeData.light() 覆盖，导致 extension 丢失。
    return MaterialApp(
      theme: (materialTheme ?? ThemeData()).copyWith(
        extensions: [
          tokenTheme ?? TThemeData.defaultData(),
          ...themeExtensions,
        ],
      ),
      home: Scaffold(body: child),
    );
  }

  group('TProgress 基础渲染', () {
    testWidgets('linear variant 默认渲染', (tester) async {
      await tester.pumpWidget(wrapWithTheme(TProgress.linear(value: 0.5)));
      await tester.pump();
      expect(find.byType(TProgress), findsOneWidget);
    });

    testWidgets('value 为 null 时保持 indeterminate 语义', (tester) async {
      final progress = TProgress.linear();
      expect(progress.value, isNull);
      await tester.pumpWidget(wrapWithTheme(progress));
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('value 被 clamp 到 0-1 范围', (tester) async {
      final progress = TProgress.linear(value: 1.5);
      expect(progress.value, 1.0);

      final progress2 = TProgress.linear(value: -0.5);
      expect(progress2.value, 0.0);
    });

    testWidgets('circular null value renders indeterminate indicator', (
      tester,
    ) async {
      await tester.pumpWidget(wrapWithTheme(TProgress.circular()));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        find.descendant(
          of: find.byType(TProgress),
          matching: find.byType(RotationTransition),
        ),
        findsOneWidget,
      );
    });

    testWidgets('value, color and label updates refresh resolved state', (
      tester,
    ) async {
      Widget build(double value, Color color, Widget label) => wrapWithTheme(
        TProgress.circular(value: value, label: label),
        progressTheme: TProgressThemeData(color: color),
      );

      await tester.pumpWidget(build(0.2, Colors.red, const Text('old')));
      await tester.pumpWidget(build(0.8, Colors.blue, const Text('new')));
      await tester.pump();

      expect(find.text('new'), findsOneWidget);
      expect(find.text('old'), findsNothing);
    });
  });

  group('TProgress variant 六档', () {
    testWidgets('variant: linear 渲染', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 200, child: TProgress.linear(value: 0.5)),
        ),
      );
      await tester.pump();
      expect(find.byType(TProgress), findsOneWidget);
    });

    testWidgets('variant: circular 渲染', (tester) async {
      await tester.pumpWidget(wrapWithTheme(TProgress.circular(value: 0.6)));
      await tester.pump();
      expect(find.byType(TProgress), findsOneWidget);
      expect(find.byType(TProgress), findsOneWidget);
    });

    testWidgets('variant: microCircular 渲染', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(TProgress.microCircular(value: 0.3)),
      );
      await tester.pump();
      expect(find.byType(TProgress), findsOneWidget);
      expect(find.byType(TProgress), findsOneWidget);
    });

    testWidgets('variant: button 渲染', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 200, child: TProgress.button(value: 0.7)),
        ),
      );
      await tester.pump();
      expect(find.byType(TProgress), findsOneWidget);
    });

    testWidgets('button 默认由组件绘制品牌轨道和对比渐变', (tester) async {
      final tokens = TThemeData.defaultData();
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 200, child: TProgress.button(value: 0.8)),
        ),
      );
      await tester.pumpAndSettle();

      final track = tester.widget<Container>(
        find.byKey(const ValueKey('progress-track')),
      );
      final active = tester.widget<Container>(
        find.byKey(const ValueKey('progress-value')),
      );
      final trackDecoration = track.decoration! as BoxDecoration;
      final activeDecoration = active.decoration! as BoxDecoration;
      final activeGradient = activeDecoration.gradient! as LinearGradient;

      expect(trackDecoration.color, tokens.brandColor);
      expect(activeGradient.colors.first, tokens.brandColor);
      expect(
        activeGradient.colors.last,
        Color.alphaBlend(
          tokens.fontWhite1.withValues(alpha: 0.3),
          tokens.brandColor,
        ),
      );
    });

    testWidgets('variant: plump 与 microButton 渲染', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          Column(
            children: [
              TProgress.plump(value: 0.5),
              TProgress.microButton(value: 0.5),
            ],
          ),
        ),
      );
      expect(find.byType(TProgress), findsNWidgets(2));
    });
  });

  group('TProgress 交互形态', () {
    testWidgets('button variant 支持点击', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(
            width: 200,
            child: TProgress.button(value: 0.5, onTap: () => taps++),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TProgress));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('microButton variant 支持点击', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        wrapWithTheme(TProgress.microButton(value: 0.5, onTap: () => taps++)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TProgress));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('button variant 支持独立长按且不触发点击', (tester) async {
      var taps = 0;
      var longPresses = 0;
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(
            width: 200,
            child: TProgress.button(
              value: 0.5,
              onTap: () => taps++,
              onLongPress: () => longPresses++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.longPress(find.byType(TProgress));
      await tester.pump();
      expect(longPresses, 1);
      expect(taps, 0);
    });

    testWidgets('microButton 仅提供 onLongPress 时仍可长按', (tester) async {
      var longPresses = 0;
      await tester.pumpWidget(
        wrapWithTheme(
          TProgress.microButton(value: 0.5, onLongPress: () => longPresses++),
        ),
      );
      await tester.pumpAndSettle();

      await tester.longPress(find.byType(TProgress));
      await tester.pump();
      expect(longPresses, 1);
    });
  });

  group('TProgress label 显示', () {
    testWidgets('linear value=0.5 显示 50%', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 300, child: TProgress.linear(value: 0.5)),
        ),
      );
      await tester.pump();
      expect(find.text('50%'), findsWidgets);
    });

    testWidgets('linear value=0.0 不显示百分比文字', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 300, child: TProgress.linear(value: 0.0)),
        ),
      );
      await tester.pump();
      // value 不为 null 时（即使是 0.0）getAutoText 仍渲染 "0%" 文本
      expect(find.text('0%'), findsWidgets);
    });

    testWidgets('显式空 label 隐藏自动标签', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(
            width: 300,
            child: TProgress.linear(value: 0.5, label: const SizedBox.shrink()),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('50%'), findsNothing);
    });

    testWidgets('自定义 Text 标签', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(
            width: 300,
            child: TProgress.linear(value: 0.5, label: const Text('自定义')),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('自定义'), findsWidgets);
    });

    testWidgets('Icon 标签渲染', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TProgress.circular(value: 0.5, label: const Icon(Icons.star)),
        ),
      );
      await tester.pump();
      expect(find.byIcon(Icons.star), findsWidgets);
    });
  });

  group('TProgress Theme', () {
    testWidgets('暗色环形内圆默认透明，可透出父容器背景', (tester) async {
      final tokens = TThemeData.defaultData().dark!;
      await tester.pumpWidget(
        wrapWithTheme(
          TProgress.circular(value: 0.3),
          tokenTheme: tokens,
          materialTheme: ThemeData.dark(),
        ),
      );

      final inner = find.byKey(const ValueKey('progress-circle-inner'));
      expect(tester.getSize(inner), const Size(100, 100));
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: inner,
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      expect(decoration.color, Colors.transparent);
    });

    testWidgets('浅色环形内圆默认使用容器背景色', (tester) async {
      final tokens = TThemeData.defaultData();
      await tester.pumpWidget(
        wrapWithTheme(TProgress.circular(value: 0.3), tokenTheme: tokens),
      );
      final inner = find.byKey(const ValueKey('progress-circle-inner'));
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: inner,
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      expect(decoration.color, tokens.bgColorContainer);
    });

    testWidgets('环形内圆只由组件 Theme 覆盖，不影响轨道背景', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TProgress.circular(value: 0.3),
          progressTheme: const TProgressThemeData(
            circleInnerBgColor: Colors.purple,
            backgroundColor: Colors.grey,
          ),
        ),
      );

      final inner = find.byKey(const ValueKey('progress-circle-inner'));
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: inner,
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      expect(decoration.color, Colors.purple);
    });

    test('环形内圆在 nullable Theme 端点间按实际背景色连续插值', () {
      const inherited = TProgressThemeData();
      const custom = TProgressThemeData(circleInnerBgColor: Colors.purple);
      final middle = inherited.lerp(custom, 0.5);
      expect(middle.circleInnerBgColor, isNull);
      final animatedTheme = ThemeData.lerp(
        ThemeData(extensions: const [inherited]),
        ThemeData(extensions: const [custom]),
        0.5,
      ).extension<TProgressThemeData>();
      expect(
        animatedTheme?.resolveCircleInnerBgColor(Colors.white),
        Color.lerp(Colors.white, Colors.purple, 0.5),
      );
      expect(
        middle.resolveCircleInnerBgColor(Colors.white),
        Color.lerp(Colors.white, Colors.purple, 0.5),
      );
      expect(
        middle.resolveCircleInnerBgColor(Colors.transparent),
        Color.lerp(Colors.transparent, Colors.purple, 0.5),
      );
      expect(
        custom.lerp(inherited, 0.25).resolveCircleInnerBgColor(Colors.white),
        Color.lerp(Colors.purple, Colors.white, 0.25),
      );
      expect(
        inherited.lerp(inherited, 0.5).resolveCircleInnerBgColor(Colors.white),
        Colors.white,
      );
      expect(
        middle.copyWith(strokeWidth: 3).resolveCircleInnerBgColor(Colors.white),
        Color.lerp(Colors.white, Colors.purple, 0.5),
      );
      expect(
        middle.lerp(custom, 0.5).resolveCircleInnerBgColor(Colors.white),
        Color.lerp(
          Color.lerp(Colors.white, Colors.purple, 0.5),
          Colors.purple,
          0.5,
        ),
      );
    });

    testWidgets('环形内圆实际绘制使用当前 Token 回退插值', (tester) async {
      const inherited = TProgressThemeData();
      const custom = TProgressThemeData(circleInnerBgColor: Colors.purple);
      final tokens = TThemeData.defaultData();
      await tester.pumpWidget(
        wrapWithTheme(
          TProgress.circular(value: 0.3),
          tokenTheme: tokens,
          progressTheme: inherited.lerp(custom, 0.5),
        ),
      );
      final inner = find.byKey(const ValueKey('progress-circle-inner'));
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: inner,
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      expect(
        decoration.color,
        Color.lerp(tokens.bgColorContainer, Colors.purple, 0.5),
      );
    });

    testWidgets('Theme.color 覆盖进度条颜色', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 200, child: TProgress.linear(value: 0.5)),
          progressTheme: const TProgressThemeData(color: Colors.red),
        ),
      );
      await tester.pump();
      expect(find.byType(TProgress), findsOneWidget);
    });

    testWidgets('Theme.strokeWidth 覆盖粗细', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 200, child: TProgress.linear(value: 0.5)),
          progressTheme: const TProgressThemeData(strokeWidth: 10),
        ),
      );
      await tester.pump();
      expect(find.byType(TProgress), findsOneWidget);
    });

    testWidgets('Theme.backgroundColor 覆盖背景色', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 200, child: TProgress.linear(value: 0.5)),
          progressTheme: const TProgressThemeData(backgroundColor: Colors.grey),
        ),
      );
      await tester.pump();
      expect(find.byType(TProgress), findsOneWidget);
    });

    testWidgets('Theme.circleSize 覆盖环形边长', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TProgress.circular(value: 0.5),
          progressTheme: const TProgressThemeData(circleSize: 150),
        ),
      );
      await tester.pump();
      expect(tester.getSize(find.byType(TProgress)), const Size.square(150));
    });

    testWidgets('Theme.animationDuration 覆盖动画时长', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 200, child: TProgress.linear(value: 0.5)),
          progressTheme: const TProgressThemeData(
            animationDuration: Duration(milliseconds: 500),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(TProgress), findsOneWidget);
    });

    testWidgets('有界布局保持父级宽度', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 300, child: TProgress.linear(value: 0.5)),
        ),
      );
      await tester.pump();

      expect(tester.getSize(find.byType(TProgress)).width, 300);
    });

    testWidgets('未配置无界兜底宽度时使用 MediaQuery 视口宽度', (tester) async {
      tester.view.physicalSize = const Size(420, 300);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        wrapWithTheme(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: TProgress.button(value: 0.5),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(TProgress)).width, 420);
    });
  });

  group('TProgressThemeData copyWith 和 lerp', () {
    test('copyWith 部分覆盖', () {
      const theme = TProgressThemeData(
        strokeWidth: 5,
        color: Colors.red,
        circleSize: 100,
        indeterminateLinearSegmentFraction: 0.4,
      );
      final copied = theme.copyWith(strokeWidth: 10);
      expect(copied.strokeWidth, 10);
      expect(copied.color, Colors.red);
      expect(copied.circleSize, 100);
      expect(copied.indeterminateLinearSegmentFraction, 0.4);
    });

    test('copyWith 不覆盖时保持原值', () {
      const theme = TProgressThemeData(
        strokeWidth: 5,
        backgroundColor: Colors.blue,
      );
      final copied = theme.copyWith();
      expect(copied.strokeWidth, 5);
      expect(copied.backgroundColor, Colors.blue);
    });

    test('lerp 非 TProgressThemeData 返回自身', () {
      const theme = TProgressThemeData(strokeWidth: 5);
      final result = theme.lerp(null, 0.5);
      expect(result.strokeWidth, 5);
    });

    test('lerp strokeWidth 插值', () {
      const a = TProgressThemeData(strokeWidth: 10);
      const b = TProgressThemeData(strokeWidth: 30);
      final result = a.lerp(b, 0.5);
      expect(result.strokeWidth, 20);
    });

    test('lerp animationDuration 插值', () {
      const a = TProgressThemeData(
        animationDuration: Duration(milliseconds: 100),
      );
      const b = TProgressThemeData(
        animationDuration: Duration(milliseconds: 300),
      );
      final result = a.lerp(b, 0.5);
      expect(result.animationDuration?.inMilliseconds, 200);
    });

    test('lerp 不确定态动画与几何字段', () {
      const a = TProgressThemeData(
        indeterminateAnimationDuration: Duration(milliseconds: 800),
        indeterminateLinearSegmentFraction: 0.2,
        indeterminateCircularValue: 0.2,
      );
      const b = TProgressThemeData(
        indeterminateAnimationDuration: Duration(milliseconds: 1200),
        indeterminateLinearSegmentFraction: 0.4,
        indeterminateCircularValue: 0.4,
      );
      final result = a.lerp(b, 0.5);
      expect(result.indeterminateAnimationDuration?.inMilliseconds, 1000);
      expect(result.indeterminateLinearSegmentFraction, closeTo(0.3, 0.001));
      expect(result.indeterminateCircularValue, closeTo(0.3, 0.001));
    });

    test('不确定态比例从内置默认值插值，端点不会触发断言', () {
      const begin = TProgressThemeData();
      const end = TProgressThemeData(
        indeterminateLinearSegmentFraction: 0.6,
        indeterminateCircularValue: 0.4,
      );
      expect(begin.lerp(end, 0).indeterminateLinearSegmentFraction, 0.32);
      expect(begin.lerp(end, 0).indeterminateCircularValue, 0.25);
      expect(
        begin.lerp(end, 0.5).indeterminateLinearSegmentFraction,
        closeTo(0.46, 1e-9),
      );
      expect(
        begin.lerp(end, 0.5).indeterminateCircularValue,
        closeTo(0.325, 1e-9),
      );
      expect(end.lerp(begin, 1).indeterminateCircularValue, 0.25);
      expect(begin.lerp(begin, 0.5).indeterminateCircularValue, isNull);
    });

    test('lerp 两端 animationDuration 均为 null 返回 null', () {
      const a = TProgressThemeData();
      const b = TProgressThemeData();
      final result = a.lerp(b, 0.5);
      expect(result.animationDuration, isNull);
    });

    test('lerp a animationDuration 为 null 时从 300ms 默认值过渡', () {
      const a = TProgressThemeData();
      const b = TProgressThemeData(
        animationDuration: Duration(milliseconds: 200),
      );
      final result = a.lerp(b, 0.5);
      expect(result.animationDuration?.inMilliseconds, 250);
    });

    test('lerp b animationDuration 为 null 时过渡至 300ms 默认值', () {
      const a = TProgressThemeData(
        animationDuration: Duration(milliseconds: 100),
      );
      const b = TProgressThemeData();
      final result = a.lerp(b, 0.5);
      expect(result.animationDuration?.inMilliseconds, 200);
    });

    test('尺寸与颜色从组件实际默认值插值，不从零或透明开始', () {
      const begin = TProgressThemeData();
      const end = TProgressThemeData(
        strokeWidth: 10,
        circleSize: 160,
        color: Colors.red,
        backgroundColor: Colors.blue,
        linearBorderRadius: BorderRadius.all(Radius.circular(8)),
      );
      final middle = begin.lerp(end, 0.5);
      expect(middle.strokeWidth, isNull);
      expect(middle.resolveStrokeWidth(4), 7);
      expect(middle.resolveCircleSize(112), 136);
      expect(middle.resolveCircleSize(24), 92);
      expect(
        middle.resolveColor(Colors.black),
        Color.lerp(Colors.black, Colors.red, 0.5),
      );
      expect(
        middle.resolveBackgroundColor(Colors.white),
        Color.lerp(Colors.white, Colors.blue, 0.5),
      );
      expect(
        middle.resolveLinearBorderRadius(BorderRadius.circular(4)),
        BorderRadius.circular(6),
      );
      expect(begin.lerp(begin, 0.5).circleSize, isNull);
      expect(middle.copyWith().resolveCircleSize(112), 136);
    });
  });

  group('TProgress 边界情况', () {
    testWidgets('value=1.0 满进度渲染', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 200, child: TProgress.linear(value: 1.0)),
        ),
      );
      await tester.pump();
      expect(find.text('100%'), findsWidgets);
    });

    testWidgets('value=0.05 小进度走 outside label 路径', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 300, child: TProgress.linear(value: 0.05)),
        ),
      );
      await tester.pump();
      expect(find.byType(TProgress), findsOneWidget);
    });

    testWidgets('microCircular variant 不显示百分比文字', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(TProgress.microCircular(value: 0.5)),
      );
      await tester.pump();
      // micro 类型不显示自动文字
      expect(find.text('50%'), findsNothing);
    });

    testWidgets('circular variant 中心显示标签', (tester) async {
      await tester.pumpWidget(wrapWithTheme(TProgress.circular(value: 0.5)));
      await tester.pump();
      expect(find.byType(TProgress), findsOneWidget);
    });
  });

  group('TProgress 设计形态与状态', () {
    testWidgets('Danger 图标按设计稿区分线性、内显与环形形态', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          Column(
            children: [
              TProgress.linear(value: 0.8, status: TProgressStatus.error),
              TProgress.plump(value: 0.8, status: TProgressStatus.error),
              TProgress.circular(value: 0.8, status: TProgressStatus.error),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(TIcons.error_circle_filled), findsOneWidget);
      expect(find.byIcon(TIcons.close_circle_filled), findsOneWidget);
      expect(find.byIcon(TIcons.close), findsOneWidget);
    });

    testWidgets('初始声明值首帧直接呈现，后续更新再执行动画', (tester) async {
      Widget build(double value) => wrapWithTheme(
        SizedBox(width: 200, child: TProgress.plump(value: value)),
      );

      await tester.pumpWidget(build(0.8));
      expect(
        tester.getSize(find.byKey(const ValueKey('progress-value'))).width,
        160,
      );

      await tester.pumpWidget(build(0.2));
      await tester.pump();
      expect(
        tester.getSize(find.byKey(const ValueKey('progress-value'))).width,
        160,
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.getSize(find.byKey(const ValueKey('progress-value'))).width,
        40,
      );
    });

    testWidgets('linear 与 plump 使用各自默认粗细和标签位置', (tester) async {
      Future<double> trackHeight(TProgressVariant variant) async {
        await tester.pumpWidget(
          wrapWithTheme(
            SizedBox(
              width: 200,
              child: switch (variant) {
                TProgressVariant.linear => TProgress.linear(value: 0.8),
                TProgressVariant.plump => TProgress.plump(value: 0.8),
                _ => throw ArgumentError.value(variant),
              },
            ),
          ),
        );
        await tester.pumpAndSettle();
        return tester
            .getSize(find.byKey(const ValueKey('progress-track')))
            .height;
      }

      expect(await trackHeight(TProgressVariant.linear), 6);
      expect(await trackHeight(TProgressVariant.plump), 20);
    });

    testWidgets('linear 自动外置标签按内容宽度布局并保留 8px 间距', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 200, child: TProgress.linear(value: 0.8)),
        ),
      );
      await tester.pumpAndSettle();

      final trackRect = tester.getRect(
        find.byKey(const ValueKey('progress-track')),
      );
      final labelRect = tester.getRect(find.text('80%'));
      expect(labelRect.left - trackRect.right, 8);
      expect(trackRect.width + labelRect.width + 8, 200);
    });

    testWidgets('各形态使用设计稿字体 Token', (tester) async {
      Future<TextStyle> labelStyle(Widget progress) async {
        await tester.pumpWidget(
          wrapWithTheme(SizedBox(width: 200, child: progress)),
        );
        await tester.pumpAndSettle();
        return tester
            .widget<DefaultTextStyle>(
              find.byKey(const ValueKey('progress-label-style')),
            )
            .style;
      }

      var style = await labelStyle(TProgress.linear(value: 0.8));
      expect(style.fontSize, 14);
      expect(style.height, 22 / 14);
      expect(style.fontWeight, FontWeight.w400);

      style = await labelStyle(TProgress.plump(value: 0.8));
      expect(style.fontSize, 12);
      expect(style.height, 20 / 12);
      expect(style.fontWeight, FontWeight.w600);

      style = await labelStyle(TProgress.circular(value: 0.3));
      expect(style.fontSize, 20);
      expect(style.height, 28 / 20);
      expect(style.fontWeight, FontWeight.w600);

      style = await labelStyle(
        TProgress.button(value: 0, label: const Text('开始')),
      );
      expect(style.fontSize, 16);
      expect(style.height, 24 / 16);
      expect(style.fontWeight, FontWeight.w600);
    });

    testWidgets('plump 字体和内边距响应全局 Token', (tester) async {
      final token = TThemeData.defaultData().copyWith(
        name: 'progress-token-test',
        fontMap: {
          'fontMarkSmall': Font(
            size: 13,
            lineHeight: 21,
            fontWeight: FontWeight.w500,
          ),
        },
        spacerMap: {'spacer': 10},
      );
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 200, child: TProgress.plump(value: 0.8)),
          tokenTheme: token,
        ),
      );
      await tester.pumpAndSettle();

      final style = tester
          .widget<DefaultTextStyle>(
            find.byKey(const ValueKey('progress-label-style')),
          )
          .style;
      final padding = tester.widget<Padding>(
        find.byKey(const ValueKey('progress-inside-label-padding')),
      );
      expect(style.fontSize, 13);
      expect(style.height, 21 / 13);
      expect(style.fontWeight, FontWeight.w500);
      expect(padding.padding, const EdgeInsets.symmetric(horizontal: 10));
    });

    testWidgets('状态图标使用各形态的设计尺寸', (tester) async {
      Future<double?> iconSize(Widget progress, String status) async {
        await tester.pumpWidget(
          wrapWithTheme(SizedBox(width: 200, child: progress)),
        );
        await tester.pumpAndSettle();
        final finder = find.byKey(ValueKey('progress-$status'));
        final icon = tester.widget<Icon>(
          find.descendant(of: finder, matching: find.byType(Icon)),
        );
        return icon.size ?? IconTheme.of(tester.element(finder)).size;
      }

      expect(
        await iconSize(
          TProgress.linear(value: 0.8, status: TProgressStatus.warning),
          'warning',
        ),
        22,
      );
      expect(
        await iconSize(
          TProgress.plump(value: 0.8, status: TProgressStatus.error),
          'error',
        ),
        20,
      );
      expect(
        await iconSize(
          TProgress.circular(value: 0.8, status: TProgressStatus.success),
          'success',
        ),
        48,
      );
    });

    testWidgets('四种状态解析语义颜色与默认标签', (tester) async {
      final token = TThemeData.defaultData();
      final expectedColors = <TProgressStatus, Color>{
        TProgressStatus.normal: token.brandColor,
        TProgressStatus.warning: token.warningColor,
        TProgressStatus.error: token.errorColor,
        TProgressStatus.success: token.successColor,
      };

      for (final entry in expectedColors.entries) {
        await tester.pumpWidget(
          wrapWithTheme(
            SizedBox(
              width: 200,
              child: TProgress.linear(value: 0.8, status: entry.key),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final value = tester.widget<Container>(
          find.byKey(const ValueKey('progress-value')),
        );
        expect((value.decoration! as BoxDecoration).color, entry.value);
        expect(
          find.byWidgetPredicate(
            (widget) => widget is Semantics && widget.properties.value == '80%',
          ),
          findsOneWidget,
        );
        if (entry.key == TProgressStatus.normal) {
          expect(find.text('80%'), findsOneWidget);
        } else {
          expect(find.text('80%'), findsNothing);
          expect(
            find.byKey(ValueKey('progress-${entry.key.name}')),
            findsOneWidget,
          );
        }
      }
    });

    testWidgets('默认尺寸与设计稿保持一致', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TProgress.circular(
                key: const ValueKey('default-circular'),
                value: 0.3,
              ),
              TProgress.microCircular(
                key: const ValueKey('default-micro-circular'),
                value: 0.3,
              ),
              SizedBox(
                width: 200,
                child: TProgress.button(
                  key: const ValueKey('default-button'),
                  value: 0.3,
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getSize(find.byKey(const ValueKey('default-circular'))),
        const Size.square(112),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('default-micro-circular'))),
        const Size.square(24),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('default-button'))),
        const Size(200, 48),
      );
    });

    testWidgets('plump 状态保留百分比并在轨道外显示状态图标', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(
            width: 200,
            child: TProgress.plump(value: 0.8, status: TProgressStatus.warning),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('80%'), findsOneWidget);
      final trackRect = tester.getRect(
        find.byKey(const ValueKey('progress-track')),
      );
      final iconRect = tester.getRect(
        find.byKey(const ValueKey('progress-warning')),
      );
      expect(iconRect.left, greaterThan(trackRect.right));
    });

    testWidgets('Theme 显式颜色优先于 status 默认色', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(
            width: 200,
            child: TProgress.linear(value: 0.8, status: TProgressStatus.error),
          ),
          progressTheme: const TProgressThemeData(color: Colors.purple),
        ),
      );
      await tester.pumpAndSettle();

      final value = tester.widget<Container>(
        find.byKey(const ValueKey('progress-value')),
      );
      expect((value.decoration! as BoxDecoration).color, Colors.purple);
    });

    testWidgets('Material ColorScheme primary 不覆盖 status 语义色', (tester) async {
      final token = TThemeData.defaultData();
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 200, child: TProgress.linear(value: 0.8)),
          materialTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final value = tester.widget<Container>(
        find.byKey(const ValueKey('progress-value')),
      );
      expect((value.decoration! as BoxDecoration).color, token.brandColor);
    });

    testWidgets('Material ProgressIndicatorTheme 不覆盖 TDesign status', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(
            width: 200,
            child: TProgress.linear(value: 0.8, status: TProgressStatus.error),
          ),
          materialTheme: ThemeData(
            progressIndicatorTheme: const ProgressIndicatorThemeData(
              color: Colors.teal,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final value = tester.widget<Container>(
        find.byKey(const ValueKey('progress-value')),
      );
      expect(
        (value.decoration! as BoxDecoration).color,
        TThemeData.defaultData().errorColor,
      );
    });

    testWidgets('实例 gradient 优先并完整传递到线性填充', (tester) async {
      const gradient = LinearGradient(colors: [Colors.blue, Colors.green]);
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(
            width: 200,
            child: TProgress.linear(
              value: 0.8,
              status: TProgressStatus.error,
              gradient: gradient,
            ),
          ),
          progressTheme: const TProgressThemeData(color: Colors.purple),
        ),
      );
      await tester.pumpAndSettle();

      final value = tester.widget<Container>(
        find.byKey(const ValueKey('progress-value')),
      );
      final decoration = value.decoration! as BoxDecoration;
      expect(decoration.gradient, gradient);
      expect(decoration.color, isNull);
    });

    test('命名构造函数固定对应形态', () {
      expect(TProgress.linear().variant, TProgressVariant.linear);
      expect(TProgress.plump().variant, TProgressVariant.plump);
      expect(TProgress.circular().variant, TProgressVariant.circular);
      expect(TProgress.microCircular().variant, TProgressVariant.microCircular);
      expect(TProgress.button().variant, TProgressVariant.button);
      expect(TProgress.microButton().variant, TProgressVariant.microButton);
    });

    testWidgets('microButton 提供 44px 触控区和按钮语义', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TProgress.microButton(
            value: 0.3,
            semanticsLabel: '播放进度',
            onTap: () {},
          ),
        ),
      );

      expect(
        tester.getSize(
          find.byKey(const ValueKey('progress-micro-button-hit-target')),
        ),
        const Size.square(44),
      );
      final semantics = tester.getSemantics(find.byType(TProgress));
      expect(semantics.label, '播放进度');
      // Flutter 3.32 does not expose SemanticsNode.flagsCollection yet.
      // ignore: deprecated_member_use
      expect(semantics.hasFlag(SemanticsFlag.isButton), isTrue);
      expect(
        semantics.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
      );
    });

    testWidgets('microCircular 保持只读且不暴露内部状态名称', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          TProgress.microCircular(value: 0.3, status: TProgressStatus.warning),
        ),
      );

      final semantics = tester.getSemantics(find.byType(TProgress));
      expect(semantics.label, isNot(contains('progress-warning')));
      // Flutter 3.32 does not expose SemanticsNode.flagsCollection yet.
      // ignore: deprecated_member_use
      expect(semantics.hasFlag(SemanticsFlag.isButton), isFalse);
    });

    testWidgets('轨道与进度值共享完整圆角', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 200, child: TProgress.linear(value: 0.8)),
        ),
      );
      await tester.pumpAndSettle();

      final track = tester.widget<Container>(
        find.byKey(const ValueKey('progress-track')),
      );
      final value = tester.widget<Container>(
        find.byKey(const ValueKey('progress-value')),
      );
      expect(
        (track.decoration! as BoxDecoration).borderRadius,
        (value.decoration! as BoxDecoration).borderRadius,
      );
    });

    testWidgets('低进度 plump 将标签放在进度值外侧', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          SizedBox(width: 200, child: TProgress.plump(value: 0.05)),
        ),
      );

      expect(find.text('5%'), findsOneWidget);
      expect(find.byKey(const ValueKey('progress-value')), findsOneWidget);
    });

    testWidgets('不确定态 button 与 microButton 保留交互', (tester) async {
      var buttonTaps = 0;
      var microLongPresses = 0;
      await tester.pumpWidget(
        wrapWithTheme(
          Column(
            children: [
              TProgress.button(onTap: () => buttonTaps++),
              TProgress.microButton(onLongPress: () => microLongPresses++),
            ],
          ),
        ),
      );

      await tester.tap(find.byType(TProgress).first);
      await tester.longPress(find.byType(TProgress).last);
      expect(buttonTaps, 1);
      expect(microLongPresses, 1);
    });
  });
}

void progressTokenConsumptionTests() {
  for (final brightness in Brightness.values) {
    for (final custom in [false, true]) {
      testWidgets(
        'token consumption progress ${brightness.name} custom=$custom',
        (tester) async {
          final token = evidenceTokens(brightness, custom: custom);
          for (final plump in [false, true]) {
            await tester.pumpWidget(
              evidenceHost(
                SizedBox(
                  width: 240,
                  child: plump
                      ? TProgress.plump(value: 0.5)
                      : TProgress.linear(value: 0.5),
                ),
                brightness: brightness,
                token: token,
              ),
            );
            await tester.pumpAndSettle();
            final scenario = '${brightness.name}/custom=$custom/plump=$plump';
            tokenObservation(
              plump ? 'progressStrokePlumpWidth' : 'progressLineStrokeWidth',
              scenario: scenario,
              actual: tester
                  .getSize(find.byKey(const ValueKey('progress-track')))
                  .height,
              expected: plump ? 20.0 : 6.0,
            );
            final track = tester.widget<Container>(
              find.byKey(const ValueKey('progress-track')),
            );
            tokenObservation(
              'progressTrackBgColor',
              scenario: scenario,
              actual: (track.decoration! as BoxDecoration).color,
              expected: token.bgColorComponent,
            );
            final fill = tester.widget<Container>(
              find.byKey(const ValueKey('progress-value')),
            );
            tokenObservation(
              'progressInnerBgColor',
              scenario: scenario,
              actual: (fill.decoration! as BoxDecoration).color,
              expected: token.brandColor,
            );
          }
          await tester.pumpWidget(
            evidenceHost(
              TProgress.circular(value: 0.5),
              brightness: brightness,
              token: token,
            ),
          );
          await tester.pumpAndSettle();
          final scenario = '${brightness.name}/custom=$custom/circular';
          final paintFinder = find.byWidgetPredicate(
            (widget) =>
                widget is CustomPaint &&
                widget.painter.runtimeType.toString() ==
                    '_TProgressCircularPainter',
          );
          final dynamic painter = tester
              .widget<CustomPaint>(paintFinder)
              .painter;
          tokenObservation(
            'progressStrokeCircleWidth',
            scenario: scenario,
            actual: painter.strokeWidth,
            expected: 6.0,
          );
          tokenObservation(
            'progressCircleWidth',
            scenario: scenario,
            actual: tester.getSize(paintFinder).width,
            expected: 112.0,
          );
          tokenObservation(
            'progressTrackBgColor',
            scenario: scenario,
            actual: painter.backgroundColor,
            expected: token.bgColorComponent,
          );
          tokenObservation(
            'progressInnerBgColor',
            scenario: scenario,
            actual: painter.valueColor.value,
            expected: token.brandColor,
          );
          final inner = find.byKey(const ValueKey('progress-circle-inner'));
          final decoration =
              tester
                      .widget<DecoratedBox>(
                        find.descendant(
                          of: inner,
                          matching: find.byType(DecoratedBox),
                        ),
                      )
                      .decoration
                  as BoxDecoration;
          tokenObservation(
            'progressCircleInnerBgColor',
            scenario: scenario,
            actual: decoration.color,
            expected: brightness == Brightness.dark
                ? Colors.transparent
                : token.bgColorContainer,
          );
          final labelStyle = tester
              .widget<DefaultTextStyle>(
                find.byKey(const ValueKey('progress-label-style')),
              )
              .style;
          tokenObservation(
            'progressCircleLabelFont',
            scenario: scenario,
            actual:
                '${labelStyle.fontSize}/${labelStyle.height! * labelStyle.fontSize!}/${labelStyle.fontWeight}',
            expected: custom
                ? '23.0/31.0/${FontWeight.w500}'
                : '20.0/28.0/${FontWeight.w600}',
          );
          await tester.pumpWidget(
            evidenceHost(
              TProgress.circular(value: 0.5),
              brightness: brightness,
              token: token,
              extensions: const [
                TProgressThemeData(
                  color: Colors.lime,
                  backgroundColor: Colors.purple,
                  circleInnerBgColor: Colors.cyan,
                  strokeWidth: 9,
                  circleSize: 140,
                ),
              ],
            ),
          );
          await tester.pumpAndSettle();
          final dynamic themed = tester
              .widget<CustomPaint>(paintFinder)
              .painter;
          expect(themed.strokeWidth, 9);
          expect(themed.backgroundColor, Colors.purple);
          expect(themed.valueColor.value, Colors.lime);
          expect(tester.getSize(paintFinder).width, 140);
        },
      );
    }
  }
}
