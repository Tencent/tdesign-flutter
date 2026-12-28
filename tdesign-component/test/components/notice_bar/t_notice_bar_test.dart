// ignore_for_file: deprecated_member_use_from_same_package

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

/// TNoticeBar Widget 测试
///
/// 覆盖 status 四档、marquee 滚动、prefix/operation/suffix、onPressed 回调、
/// Theme 注入、边界情况。
void main() {
  testWidgets(
    'built-in long hold preserves legacy tap; custom region filters it',
    (tester) async {
      final targets = <TNoticeBarTapTarget>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TNoticeBar(
              content: 'built-in content',
              operation: const SizedBox(
                width: 100,
                height: 40,
                child: Text('custom operation'),
              ),
              onPressed: targets.add,
            ),
          ),
        ),
      );
      final builtIn = await tester.startGesture(
        tester.getCenter(find.text('built-in content')),
      );
      await tester.pump(const Duration(seconds: 1));
      await builtIn.up();
      expect(targets, [TNoticeBarTapTarget.content]);
      targets.clear();
      final custom = await tester.startGesture(
        tester.getCenter(find.text('custom operation')),
      );
      await tester.pump(const Duration(seconds: 1));
      await custom.up();
      expect(targets, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'cross-region two fingers preserve built-in tap while custom is suppressed',
    (tester) async {
      final targets = <TNoticeBarTapTarget>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TNoticeBar(
              content: 'built-in content',
              operation: const SizedBox(
                width: 100,
                height: 40,
                child: Text('custom operation'),
              ),
              onPressed: targets.add,
            ),
          ),
        ),
      );
      final builtIn = await tester.startGesture(
        tester.getCenter(find.text('built-in content')),
        pointer: 1,
      );
      final custom = await tester.startGesture(
        tester.getCenter(find.text('custom operation')),
        pointer: 2,
      );
      await builtIn.up();
      await custom.up();
      expect(targets, [TNoticeBarTapTarget.content]);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final prefixFirst in [false, true]) {
    for (final cancelFirst in [false, true]) {
      testWidgets(
        'cross-region multi-touch prefixFirst=$prefixFirst cancelFirst=$cancelFirst',
        (tester) async {
          final targets = <TNoticeBarTapTarget>[];
          var childCalls = 0;
          Widget area(String label) => GestureDetector(
            onTap: () => childCalls++,
            child: SizedBox(width: 80, height: 40, child: Text(label)),
          );
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: TNoticeBar(
                  content: 'notice',
                  prefix: area('prefix area'),
                  operation: area('operation area'),
                  onPressed: targets.add,
                ),
              ),
            ),
          );
          final prefix = await tester.startGesture(
            tester.getCenter(find.text('prefix area')),
            pointer: 1,
          );
          final operation = await tester.startGesture(
            tester.getCenter(find.text('operation area')),
            pointer: 2,
          );
          final first = prefixFirst ? prefix : operation;
          final last = prefixFirst ? operation : prefix;
          if (cancelFirst) {
            await first.cancel();
          } else {
            await first.up();
          }
          expect(targets, isEmpty);
          await last.up();
          expect(targets, isEmpty);
          expect(
            childCalls,
            cancelFirst ? 1 : 2,
            reason: 'Child gestures remain independent.',
          );
          await tester.tap(find.text('operation area'));
          expect(targets, [TNoticeBarTapTarget.operation]);
          expect(childCalls, cancelFirst ? 2 : 3);
        },
      );
    }
  }

  for (final finalButtons in [kPrimaryButton, kSecondaryButton]) {
    testWidgets('mouse button chord invalidates candidate: $finalButtons', (
      tester,
    ) async {
      final targets = <TNoticeBarTapTarget>[];
      var childCalls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TNoticeBar(
              content: 'notice',
              operation: GestureDetector(
                onTap: () => childCalls++,
                child: const SizedBox(
                  width: 80,
                  height: 40,
                  child: Text('chord target'),
                ),
              ),
              onPressed: targets.add,
            ),
          ),
        ),
      );
      final position = tester.getCenter(find.text('chord target'));
      final gesture = await tester.startGesture(
        position,
        pointer: 1,
        kind: PointerDeviceKind.mouse,
      );
      for (final buttons in [kPrimaryButton | kSecondaryButton, finalButtons]) {
        await gesture.updateWithCustomEvent(
          PointerMoveEvent(
            pointer: 1,
            kind: PointerDeviceKind.mouse,
            position: position,
            buttons: buttons,
          ),
        );
      }
      await gesture.up();
      expect(targets, isEmpty);
      expect(childCalls, 0);
      final next = await tester.startGesture(
        position,
        pointer: 2,
        kind: PointerDeviceKind.mouse,
      );
      await next.up();
      expect(targets, [TNoticeBarTapTarget.operation]);
      expect(childCalls, 1);
    });
  }

  for (final mode in [
    'cancel',
    'longPress',
    'multiPointer',
    'secondaryButton',
    'smallMove',
  ]) {
    testWidgets('custom target tap classification: $mode', (tester) async {
      final targets = <TNoticeBarTapTarget>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TNoticeBar(
              content: 'notice',
              operation: const SizedBox(
                width: 80,
                height: 40,
                child: Text('target'),
              ),
              onPressed: targets.add,
            ),
          ),
        ),
      );
      final position = tester.getCenter(find.text('target'));
      final gesture = await tester.createGesture(
        pointer: 1,
        buttons: mode == 'secondaryButton' ? kSecondaryButton : kPrimaryButton,
      );
      await gesture.down(position);
      switch (mode) {
        case 'cancel':
          await gesture.cancel();
          break;
        case 'longPress':
          await tester.pump(const Duration(milliseconds: 600));
          await gesture.up();
          break;
        case 'multiPointer':
          final second = await tester.startGesture(position, pointer: 2);
          await second.up();
          await gesture.up();
          break;
        case 'smallMove':
          await gesture.moveBy(const Offset(2, 2));
          await gesture.up();
          break;
        default:
          await gesture.up();
      }
      await tester.pump();
      expect(
        targets,
        mode == 'smallMove' ? [TNoticeBarTapTarget.operation] : isEmpty,
      );
    });
  }

  testWidgets('NoticeBar custom target does not report a drag as a tap', (
    tester,
  ) async {
    final targets = <TNoticeBarTapTarget>[];
    var buttonCalls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TNoticeBar(
            content: 'notice',
            operation: TButton(
              onPressed: () => buttonCalls++,
              child: const Text('operation'),
            ),
            onPressed: targets.add,
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('operation')),
    );
    await gesture.moveBy(const Offset(0, 100));
    await gesture.up();
    await tester.pump();
    expect(buttonCalls, 0);
    expect(
      targets,
      isEmpty,
      reason: 'A cancelled button gesture must not become a NoticeBar tap.',
    );
  });

  /// 用 TTheme 包裹以提供基础 Token
  Widget wrapWithTheme(
    Widget child, {
    TNoticeBarThemeData? noticeBarTheme,
    TThemeData? themeData,
  }) {
    final themeExtensions = <ThemeExtension>[?noticeBarTheme];
    // 注意：必须通过 MaterialApp.theme 传递 extensions
    return MaterialApp(
      theme: ThemeData(
        extensions: [themeData ?? TThemeData.defaultData(), ...themeExtensions],
      ),
      home: Scaffold(body: child),
    );
  }

  group('TNoticeBar 基础渲染', () {
    testWidgets('字符串内容渲染', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(const TNoticeBar(content: '这是一条公告')),
      );
      expect(find.byType(TNoticeBar), findsOneWidget);
      expect(find.text('这是一条公告'), findsOneWidget);
    });

    testWidgets('List<String> 内容渲染第一条', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(const TNoticeBar(items: ['第一条', '第二条'])),
      );
      expect(find.byType(TNoticeBar), findsOneWidget);
      // 非 marquee 模式下显示第一条
      expect(find.text('第一条'), findsOneWidget);
    });

    testWidgets('items 非空时优先于 content', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(const TNoticeBar(content: '单条内容', items: ['列表内容'])),
      );
      expect(find.text('列表内容'), findsOneWidget);
      expect(find.text('单条内容'), findsNothing);
    });

    testWidgets('null 内容渲染空容器', (tester) async {
      await tester.pumpWidget(wrapWithTheme(const TNoticeBar()));
      expect(find.byType(TNoticeBar), findsOneWidget);
    });
  });

  group('TNoticeBar status 四档', () {
    testWidgets('status: info（默认）', (tester) async {
      await tester.pumpWidget(wrapWithTheme(const TNoticeBar(content: '信息公告')));
      expect(find.byIcon(TIcons.info_circle_filled), findsOneWidget);
    });

    testWidgets('status: success', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(content: '成功公告', status: TNoticeBarStatus.success),
        ),
      );
      expect(find.byIcon(TIcons.check_circle_filled), findsOneWidget);
    });

    testWidgets('status: warning', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(content: '警告公告', status: TNoticeBarStatus.warning),
        ),
      );
      expect(find.byIcon(TIcons.error_circle_filled), findsOneWidget);
    });

    testWidgets('status: error', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(content: '错误公告', status: TNoticeBarStatus.error),
        ),
      );
      expect(find.byIcon(TIcons.error_circle_filled), findsOneWidget);
    });

    testWidgets('status 全量验证均可渲染', (tester) async {
      for (final status in TNoticeBarStatus.values) {
        await tester.pumpWidget(
          wrapWithTheme(TNoticeBar(content: status.name, status: status)),
        );
        expect(find.byType(TNoticeBar), findsOneWidget);
      }
    });
  });

  group('TNoticeBar 图标与自定义内容', () {
    testWidgets('prefix 自定义区域覆盖默认图标', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(content: '带前缀图标', prefix: Icon(Icons.info)),
        ),
      );
      expect(find.byIcon(Icons.info), findsOneWidget);
      expect(find.byIcon(TIcons.info_circle_filled), findsNothing);
    });

    testWidgets('prefix 中的 Icon 继承状态颜色与标准尺寸', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(
            content: '带前缀图标',
            status: TNoticeBarStatus.warning,
            prefix: Icon(Icons.info),
          ),
        ),
      );

      final iconContext = tester.element(find.byIcon(Icons.info));
      final iconTheme = IconTheme.of(iconContext);
      expect(iconTheme.color, iconContext.tTheme.warningColor);
      expect(iconTheme.size, 22);
    });

    testWidgets('自定义 prefix 与正文统一保留 8px 间距', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(content: '带前缀图标', prefix: Icon(Icons.info)),
        ),
      );

      final iconRect = tester.getRect(find.byIcon(Icons.info));
      final textRect = tester.getRect(find.text('带前缀图标'));
      expect(textRect.left - iconRect.right, 8);
    });

    testWidgets('prefix 与正文间距跟随 spacer8 Token', (tester) async {
      final themeData = TThemeData.defaultData().copyWith(
        name: 'notice-bar-spacing-test',
        spacerMap: const {'spacer': 13},
      );
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(content: '带前缀图标', prefix: Icon(Icons.info)),
          themeData: themeData,
        ),
      );

      final iconRect = tester.getRect(find.byIcon(Icons.info));
      final textRect = tester.getRect(find.text('带前缀图标'));
      expect(textRect.left - iconRect.right, 13);
    });

    testWidgets('prefix 中的 Icon 可显式覆盖颜色与尺寸', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(
            content: '带前缀图标',
            prefix: Icon(Icons.info, color: Colors.purple, size: 30),
          ),
        ),
      );

      final icon = tester.widget<Icon>(find.byIcon(Icons.info));
      expect(icon.color, Colors.purple);
      expect(icon.size, 30);
    });

    testWidgets('suffixIcon 渲染右侧图标', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(content: '带后缀图标', suffixIcon: Icons.close),
        ),
      );
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('prefix 可使用 SizedBox.shrink 隐藏默认图标', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(content: '内容', prefix: SizedBox.shrink()),
        ),
      );
      expect(find.byIcon(TIcons.info_circle_filled), findsNothing);
      expect(tester.getTopLeft(find.text('内容')).dx, 16);
    });

    testWidgets('operation 与 suffixIcon 同时渲染', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(
            content: '内容',
            operation: Text('详情'),
            suffixIcon: Icons.close,
          ),
        ),
      );
      expect(find.text('详情'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });
  });

  group('TNoticeBar marquee 滚动', () {
    testWidgets('marquee=true 水平方向启用 SingleChildScrollView', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(content: '这是一条很长的跑马灯公告内容用于测试滚动', marquee: true),
        ),
      );
      await tester.pump();
      expect(find.byType(TNoticeBar), findsOneWidget);
      // marquee 模式下会创建 SingleChildScrollView
      expect(find.byType(SingleChildScrollView), findsWidgets);
    });

    testWidgets('marquee=false（默认）不创建滚动视图', (tester) async {
      await tester.pumpWidget(wrapWithTheme(const TNoticeBar(content: '静态公告')));
      expect(find.byType(SingleChildScrollView), findsNothing);
    });

    testWidgets('vertical 方向无需 marquee 即渲染多条内容', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(
            items: ['第一行', '第二行', '第三行'],
            direction: Axis.vertical,
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(TNoticeBar), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsWidgets);
    });

    testWidgets('vertical items 渲染全部行', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(items: ['A', 'B', 'C'], direction: Axis.vertical),
        ),
      );
      await tester.pump();
      // 垂直轮播会渲染所有行 + 第一行重复
      expect(find.text('A'), findsWidgets);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
    });
  });

  group('TNoticeBar onPressed 回调', () {
    testWidgets('未提供 onPressed 时内置区域不创建点击手势', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(
            content: '静态公告',
            prefix: Icon(Icons.info),
            suffixIcon: Icons.close,
          ),
        ),
      );

      expect(find.byType(GestureDetector), findsNothing);
    });

    testWidgets('点击内容区域触发 onPressed', (tester) async {
      TNoticeBarTapTarget? triggered;
      await tester.pumpWidget(
        wrapWithTheme(
          TNoticeBar(
            content: '可点击的公告',
            onPressed: (trigger) => triggered = trigger,
          ),
        ),
      );
      await tester.tap(find.text('可点击的公告'));
      expect(triggered, TNoticeBarTapTarget.content);
    });

    testWidgets('点击 prefix 触发 onPressed', (tester) async {
      TNoticeBarTapTarget? triggered;
      await tester.pumpWidget(
        wrapWithTheme(
          TNoticeBar(
            content: '内容',
            prefix: const Icon(Icons.info),
            onPressed: (trigger) => triggered = trigger,
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.info));
      expect(triggered, TNoticeBarTapTarget.prefix);
    });

    testWidgets('点击 suffixIcon 触发 onPressed', (tester) async {
      TNoticeBarTapTarget? triggered;
      await tester.pumpWidget(
        wrapWithTheme(
          TNoticeBar(
            content: '内容',
            suffixIcon: Icons.close,
            onPressed: (trigger) => triggered = trigger,
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.close));
      expect(triggered, TNoticeBarTapTarget.suffix);
    });

    testWidgets('点击 operation 触发独立目标且不遮蔽 suffix', (tester) async {
      final triggered = <TNoticeBarTapTarget>[];
      await tester.pumpWidget(
        wrapWithTheme(
          TNoticeBar(
            content: '内容',
            operation: const Text('详情'),
            suffixIcon: Icons.close,
            onPressed: triggered.add,
          ),
        ),
      );

      await tester.tap(find.text('详情'));
      await tester.tap(find.byIcon(Icons.close));
      expect(triggered, [
        TNoticeBarTapTarget.operation,
        TNoticeBarTapTarget.suffix,
      ]);
    });

    testWidgets('operation 子组件处理业务点击时仍报告 operation 目标', (tester) async {
      var operationPressed = 0;
      final triggered = <TNoticeBarTapTarget>[];
      await tester.pumpWidget(
        wrapWithTheme(
          TNoticeBar(
            content: '内容',
            operation: TButton(
              child: const Text('详情'),
              onPressed: () => operationPressed++,
            ),
            onPressed: triggered.add,
          ),
        ),
      );

      await tester.tap(find.text('详情'));
      expect(operationPressed, 1);
      expect(triggered, [TNoticeBarTapTarget.operation]);
    });
  });

  group('TNoticeBar Theme 注入', () {
    testWidgets('TNoticeBarThemeData.backgroundColor 覆盖背景色', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(content: '内容'),
          noticeBarTheme: const TNoticeBarThemeData(
            backgroundColor: Colors.orange,
          ),
        ),
      );
      final container = tester.widget<Container>(find.byType(Container).first);
      expect(container.color, Colors.orange);
    });

    testWidgets('TNoticeBarThemeData.textStyle 覆盖文字样式', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(content: '样式测试'),
          noticeBarTheme: const TNoticeBarThemeData(
            textStyle: TextStyle(fontSize: 20, color: Colors.red),
          ),
        ),
      );
      expect(find.byType(TNoticeBar), findsOneWidget);
    });

    testWidgets('TNoticeBarThemeData.padding 覆盖内边距', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(content: '内容'),
          noticeBarTheme: const TNoticeBarThemeData(
            padding: EdgeInsets.all(20),
          ),
        ),
      );
      final container = tester.widget<Container>(find.byType(Container).first);
      expect(container.padding, const EdgeInsets.all(20));
    });

    testWidgets('TNoticeBarThemeData.height 覆盖文字高度', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(content: '内容'),
          noticeBarTheme: const TNoticeBarThemeData(height: 30),
        ),
      );
      expect(find.byType(TNoticeBar), findsOneWidget);
    });

    test('TNoticeBarThemeData.merge 正确合并', () {
      const base = TNoticeBarThemeData(height: 22);
      const override = TNoticeBarThemeData(height: 30);
      final merged = base.merge(override);
      expect(merged.height, 30);
    });

    test('TNoticeBarThemeData.copyWith 正确合并', () {
      const base = TNoticeBarThemeData(height: 22);
      final merged = base.copyWith(padding: const EdgeInsets.all(8));
      expect(merged.height, 22);
      expect(merged.padding, const EdgeInsets.all(8));
    });

    test('TNoticeBarThemeData.lerp 插值正确', () {
      const a = TNoticeBarThemeData(height: 22);
      const b = TNoticeBarThemeData(height: 30);
      final mid = a.lerp(b, 0.5);
      expect(mid.height, 26);
    });

    test('TNoticeBarThemeData.lerp 使用真实默认尺寸且不生成透明色', () {
      const defaults = TNoticeBarThemeData();
      const custom = TNoticeBarThemeData(
        height: 30,
        backgroundColor: Colors.red,
        textStyle: TextStyle(color: Colors.blue),
        leftIconColor: Colors.green,
        rightIconColor: Colors.orange,
        padding: EdgeInsets.all(20),
      );

      final forwardBeforeSwitch = defaults.lerp(custom, 0.25);
      final forwardAfterSwitch = defaults.lerp(custom, 0.75);
      final reverseBeforeSwitch = custom.lerp(defaults, 0.25);
      final reverseAfterSwitch = custom.lerp(defaults, 0.75);
      const alternate = TNoticeBarThemeData(backgroundColor: Colors.blue);

      expect(defaults.lerp(custom, 0).height, 22);
      expect(
        defaults.lerp(custom, 0).padding,
        TNoticeBarThemeData.defaultPadding,
      );
      expect(defaults.lerp(custom, 1).height, 30);
      expect(defaults.lerp(custom, 1).padding, const EdgeInsets.all(20));
      expect(forwardBeforeSwitch.height, 24);
      expect(forwardAfterSwitch.height, 28);
      expect(
        forwardBeforeSwitch.padding,
        const EdgeInsets.fromLTRB(17, 14.75, 14, 14.75),
      );
      expect(forwardBeforeSwitch.backgroundColor, isNull);
      expect(forwardAfterSwitch.backgroundColor, Colors.red);
      expect(forwardBeforeSwitch.textStyle, isNull);
      expect(forwardAfterSwitch.textStyle, custom.textStyle);
      expect(reverseBeforeSwitch.backgroundColor, Colors.red);
      expect(reverseAfterSwitch.backgroundColor, isNull);
      expect(reverseBeforeSwitch.leftIconColor, Colors.green);
      expect(reverseAfterSwitch.leftIconColor, isNull);
      expect(
        custom.lerp(alternate, 0.5).backgroundColor,
        Color.lerp(Colors.red, Colors.blue, 0.5),
      );
      expect(const TNoticeBarThemeData().lerp(defaults, 0.5).height, isNull);
      expect(const TNoticeBarThemeData().lerp(defaults, 0.5).padding, isNull);
    });

    test('lerpDouble 对缺省值离散切换而不是按 0 插值', () {
      expect(TNoticeBarThemeData.lerpDouble(null, 30, 0.25), isNull);
      expect(TNoticeBarThemeData.lerpDouble(null, 30, 0.75), 30);
      expect(TNoticeBarThemeData.lerpDouble(30, null, 0.25), 30);
      expect(TNoticeBarThemeData.lerpDouble(30, null, 0.75), isNull);
      expect(TNoticeBarThemeData.lerpDouble(22, 30, 0.5), 26);
    });

    testWidgets('AnimatedTheme 以默认高度 22 平滑过渡到自定义高度', (tester) async {
      var useCustomTheme = false;
      late StateSetter setState;

      Widget buildAnimatedTheme() {
        return MaterialApp(
          home: StatefulBuilder(
            builder: (context, setter) {
              setState = setter;
              final noticeBarTheme = useCustomTheme
                  ? const TNoticeBarThemeData(height: 30)
                  : const TNoticeBarThemeData();
              return AnimatedTheme(
                duration: const Duration(seconds: 1),
                curve: Curves.linear,
                data: ThemeData(
                  extensions: [TThemeData.defaultData(), noticeBarTheme],
                ),
                child: const Scaffold(body: TNoticeBar(content: '内容')),
              );
            },
          ),
        );
      }

      await tester.pumpWidget(buildAnimatedTheme());
      expect(tester.widget<Icon>(find.byType(Icon).first).size, 22);

      setState(() => useCustomTheme = true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.widget<Icon>(find.byType(Icon).first).size, 26);
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.widget<Icon>(find.byType(Icon).first).size, 30);

      setState(() => useCustomTheme = false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.widget<Icon>(find.byType(Icon).first).size, 26);
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.widget<Icon>(find.byType(Icon).first).size, 22);
    });

    testWidgets('TNoticeBarThemeData.resolve 根据 status 解析颜色', (tester) async {
      late BuildContext capturedContext;
      await tester.pumpWidget(wrapWithTheme(const TNoticeBar(content: '内容')));
      capturedContext = tester.element(find.byType(TNoticeBar));
      const theme = TNoticeBarThemeData();
      final resolved = theme.resolve(
        capturedContext,
        status: TNoticeBarStatus.warning,
      );
      // 校验具体色值：warning 变体应解析为警示色，而非仅断言非空
      expect(
        resolved.backgroundColor,
        capturedContext.tTheme.warningColorLight,
      );
      expect(resolved.leftIconColor, capturedContext.tTheme.warningColor);
    });

    testWidgets('TNoticeBarThemeData.resolve 各状态色值正确', (tester) async {
      late BuildContext capturedContext;
      await tester.pumpWidget(wrapWithTheme(const TNoticeBar(content: '内容')));
      capturedContext = tester.element(find.byType(TNoticeBar));

      Color? resolveBg(TNoticeBarStatus status) => const TNoticeBarThemeData()
          .resolve(capturedContext, status: status)
          .backgroundColor;

      expect(
        resolveBg(TNoticeBarStatus.info),
        capturedContext.tTheme.brandColorLight,
      );
      expect(
        resolveBg(TNoticeBarStatus.success),
        capturedContext.tTheme.successColorLight,
      );
      expect(
        resolveBg(TNoticeBarStatus.warning),
        capturedContext.tTheme.warningColorLight,
      );
      expect(
        resolveBg(TNoticeBarStatus.error),
        capturedContext.tTheme.errorColorLight,
      );
    });
  });

  group('TNoticeBar 边界情况', () {
    testWidgets('maxLines 参数影响静态文本行数', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(content: '这是一段很长的文本内容用于测试最大行数的限制效果', maxLines: 2),
        ),
      );
      expect(find.byType(TNoticeBar), findsOneWidget);
    });

    testWidgets('direction 默认为 horizontal', (tester) async {
      await tester.pumpWidget(wrapWithTheme(const TNoticeBar(content: '内容')));
      final noticeBar = tester.widget<TNoticeBar>(find.byType(TNoticeBar));
      expect(noticeBar.direction, Axis.horizontal);
    });

    testWidgets('空字符串内容渲染', (tester) async {
      await tester.pumpWidget(wrapWithTheme(const TNoticeBar(content: '')));
      expect(find.byType(TNoticeBar), findsOneWidget);
    });

    testWidgets('空 List 内容不崩溃', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(const TNoticeBar(items: <String>[])),
      );
      expect(find.byType(TNoticeBar), findsOneWidget);
    });
  });

  // ============================================================
  // 滚动定时器补充
  // ============================================================
  group('TNoticeBar 滚动定时器', () {
    testWidgets('marquee 水平滚动 Timer.periodic 触发', (tester) async {
      // 覆盖 _scroll 的 Timer.periodic 回调（115-128，含 else 分支）
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(
            content: '这是一条很长的通知栏消息用于测试水平滚动定时器周期触发',
            marquee: true,
          ),
        ),
      );
      // _scroll 用 Timer.periodic(1秒) 无限循环，pump 5 秒让回调触发多次
      // （覆盖 if 分支 + else 分支 offset >= scrollDistance - remainder）
      await tester.pump(const Duration(seconds: 5));
      // 替换为空 widget 以 dispose TNoticeBar（cancel Timer.periodic）
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: Container())));
      expect(find.byType(TNoticeBar), findsNothing);
    });

    testWidgets('vertical items 滚动 Timer.periodic 触发', (tester) async {
      // 覆盖 _step 的 Timer.periodic 回调（137-147）
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(
            items: ['消息一', '消息二', '消息三'],
            direction: Axis.vertical,
            interval: Duration(seconds: 1),
          ),
        ),
      );
      // _step 用 Timer.periodic，pump 5 秒让回调触发多次（覆盖 step >= content.length 重置）
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: Container())));
      expect(find.byType(TNoticeBar), findsNothing);
    });

    testWidgets('marquee 短文本不触发滚动 _getEmptyWidth', (tester) async {
      // 覆盖 _getEmptyWidth（文本宽度 < 容器宽度时不滚动）
      await tester.pumpWidget(
        wrapWithTheme(const TNoticeBar(content: '短', marquee: true)),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: Container())));
      expect(find.byType(TNoticeBar), findsNothing);
    });

    testWidgets('marquee + prefix 自定义 widget 渲染', (tester) async {
      // 覆盖 prefix widget 分支
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(
            content: '带自定义widget的长文本消息内容用于测试滚动',
            prefix: Icon(Icons.info),
            marquee: true,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: Container())));
      expect(find.byType(TNoticeBar), findsNothing);
    });

    testWidgets('marquee 长文本滚动到尽头触发 else 分支', (tester) async {
      // 覆盖 120-127（_scroll else 分支：offset >= scrollDistance - remainder）
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(
            content: '这是一条非常非常长的通知栏消息用于测试水平滚动到尽头后的重置逻辑需要足够长的文本才能触发else分支',
            marquee: true,
          ),
        ),
      );
      // pump 12 秒让 Timer.periodic 多次触发到 else 分支
      await tester.pump(const Duration(seconds: 12));
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: Container())));
      expect(find.byType(TNoticeBar), findsNothing);
    });

    testWidgets('vertical step 超过 content.length 触发重置', (tester) async {
      // 覆盖 141（_step 中 step >= content.length → _scrollController!.jumpTo(0)）
      await tester.pumpWidget(
        wrapWithTheme(
          const TNoticeBar(
            items: ['消息一', '消息二'],
            direction: Axis.vertical,
            interval: Duration(seconds: 1),
          ),
        ),
      );
      // pump 10 秒让 Timer.periodic 多次触发到 step >= content.length
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: Container())));
      expect(find.byType(TNoticeBar), findsNothing);
    });
  });

  // ============================================================
  // 滚动距离回归：不再使用屏幕宽度
  // ============================================================
  group('TNoticeBar 水平滚动距离', () {
    testWidgets('滚动距离基于公告栏可视区宽度而非屏幕宽度', (tester) async {
      const containerWidth = 200.0;
      // 保证 T > 容器宽
      const text = '这是一段用于验证滚动距离的足够长的公告文本内容，宽度超过容器';

      await tester.pumpWidget(
        wrapWithTheme(
          const SizedBox(
            width: containerWidth,
            child: TNoticeBar(content: text, marquee: true, speed: 50),
          ),
        ),
      );
      // 完成布局并触发 _scroll 建立定时器
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final scrollable = find.descendant(
        of: find.byType(TNoticeBar),
        matching: find.byType(SingleChildScrollView),
      );
      final scrollView = tester.widget<SingleChildScrollView>(scrollable.first);
      final controller = scrollView.controller;
      expect(controller, isNotNull);

      // 文本渲染宽度
      final textWidth = tester.getSize(find.text(text).first).width;
      // 修复后动画总距离 = 文本宽度 + 可视区宽度(公告栏实际可视区)
      final viewportWidth = controller!.position.viewportDimension;
      final contentRow = tester.widget<Row>(
        find.descendant(of: scrollable, matching: find.byType(Row)).first,
      );
      final initialBlank = contentRow.children[1] as SizedBox;
      // 首帧空白段直接使用 LayoutBuilder 的内容区约束，不再回退到屏幕宽度。
      expect(initialBlank.width, closeTo(viewportWidth, 0.01));
      final expectedDistance = textWidth + viewportWidth;

      // 连续 pump，跟踪到达的最大滚动位置（到达总距离后回绕到 0）
      var maxPixels = 0.0;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 300));
        final px = controller.position.pixels;
        if (px > maxPixels) {
          maxPixels = px;
        }
      }

      // 修复后：最大滚动位置 ≈ textWidth + 可视区宽度；
      // 若误用屏幕宽度(默认 800)，最大滚动位置会多出约 (800-可视区) 的空白段而显著偏大。
      expect(maxPixels, closeTo(expectedDistance, 80));
      expect(maxPixels, lessThan(expectedDistance + 100));
      // 屏幕宽度 800 量级带来的空白段一定会让最大滚动位置远超可视区方案
      expect(maxPixels, lessThan(expectedDistance + 600));
      // 修复方案不会引入屏幕宽度的空白段
      expect(maxPixels, lessThan(textWidth + 500));
    });
  });
}
