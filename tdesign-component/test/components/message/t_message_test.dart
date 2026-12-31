import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

void main() {
  testWidgets('Message releases an unpainted session with its Overlay', (
    tester,
  ) async {
    late BuildContext messageContext;
    var dismissed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            messageContext = context;
            return const SizedBox();
          },
        ),
      ),
    );
    final handle = TMessage.show(
      context: messageContext,
      content: 'pending',
      duration: null,
      onDismissed: () => dismissed++,
    );
    expect(handle.isShowing, isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(handle.isShowing, isFalse);
    expect(dismissed, 1);
    handle.dismiss();
    expect(handle.isShowing, isFalse);
    expect(dismissed, 1);
  });

  _marqueeTypographyRegression();
  Widget wrap(
    Widget child, {
    TMessageThemeData? messageTheme,
    Size mediaSize = const Size(375, 812),
    EdgeInsets mediaPadding = EdgeInsets.zero,
  }) {
    return MaterialApp(
      theme: messageTheme == null
          ? TThemeBuilder.light(TThemeData.defaultData())
          : TThemeBuilder.light(
              TThemeData.defaultData(),
            ).mergeExtension(messageTheme),
      home: Builder(
        builder: (context) {
          // 继承 MaterialApp 从 view 创建的 MediaQuery（含 accessibility 设置），
          // 仅覆盖测试所需的 size 与 padding。
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(size: mediaSize, padding: mediaPadding),
            child: Scaffold(body: Stack(children: [child])),
          );
        },
      ),
    );
  }

  group('TMessage 渲染', () {
    testWidgets('构造后显示内容与默认图标', (tester) async {
      await tester.pumpWidget(wrap(const TMessage(content: '消息')));
      await tester.pump();
      expect(find.text('消息'), findsOneWidget);
      expect(find.byIcon(TIcons.error_circle_filled), findsOneWidget);
    });

    testWidgets('四种语义状态图标均可渲染', (tester) async {
      for (final status in TMessageStatus.values) {
        await tester.pumpWidget(
          wrap(TMessage(content: status.name, status: status)),
        );
        await tester.pump();
        expect(find.text(status.name), findsOneWidget);
      }
    });

    testWidgets('可隐藏或自定义图标', (tester) async {
      await tester.pumpWidget(
        wrap(const TMessage(content: '无图标', showIcon: false, duration: null)),
      );
      expect(find.byType(Icon), findsNothing);

      await tester.pumpWidget(
        wrap(
          const TMessage(
            content: '自定义图标',
            icon: Icon(Icons.star),
            duration: null,
          ),
        ),
      );
      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('操作组件保留自身外观与点击行为', (tester) async {
      var pressed = false;
      await tester.pumpWidget(
        wrap(
          TMessage(
            content: '带链接',
            duration: null,
            action: TLink(
              colorPreset: TLinkColorPreset.danger,
              onPressed: () => pressed = true,
              child: const Text('详情'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('详情'));
      expect(pressed, isTrue);
    });

    testWidgets('长内容配合操作和关闭按钮不应溢出', (tester) async {
      const longAction = '这是一个非常非常非常长的操作文案用于验证不会换行';
      await tester.pumpWidget(
        wrap(
          TMessage(
            content: '这是一段非常非常非常长的消息内容用于验证布局不会被撑坏',
            duration: null,
            showCloseButton: true,
            action: TLink(
              child: const Text(
                longAction,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onPressed: () {},
            ),
          ),
        ),
      );

      final contentText = tester.widget<Text>(
        find.text('这是一段非常非常非常长的消息内容用于验证布局不会被撑坏'),
      );
      final actionText = tester.widget<Text>(find.text(longAction));
      expect(contentText.maxLines, 1);
      expect(contentText.overflow, TextOverflow.ellipsis);
      expect(actionText.maxLines, 1);
      expect(actionText.overflow, TextOverflow.ellipsis);
      expect(find.byIcon(TIcons.close), findsOneWidget);
    });

    testWidgets('窄屏时消息宽度收口到可用区域', (tester) async {
      await tester.pumpWidget(
        wrap(
          const TMessage(content: '窄屏消息', duration: null),
          mediaSize: const Size(320, 640),
        ),
      );

      final box = tester.widget<SizedBox>(
        find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox && widget.height == 48 && widget.width == 288,
        ),
      );
      expect(box.width, 288);
      final positioned = tester.widget<AnimatedPositioned>(
        find.byType(AnimatedPositioned),
      );
      expect(positioned.left, 16);
    });

    testWidgets('关闭按钮完成关闭生命周期', (tester) async {
      var pressed = false;
      var dismissed = false;
      await tester.pumpWidget(
        wrap(
          TMessage(
            content: '可关闭',
            duration: null,
            showCloseButton: true,
            onCloseButtonPressed: () => pressed = true,
            onDismissed: () => dismissed = true,
          ),
        ),
      );
      await tester.tap(find.byIcon(TIcons.close));
      await tester.pump(const Duration(milliseconds: 300));
      expect(pressed, isTrue);
      expect(dismissed, isTrue);
      expect(find.text('可关闭'), findsNothing);
    });

    testWidgets('自定义关闭按钮生效', (tester) async {
      await tester.pumpWidget(
        wrap(
          const TMessage(
            content: '自定义关闭',
            duration: null,
            closeButton: Text('关闭'),
          ),
        ),
      );
      expect(find.text('关闭'), findsOneWidget);
      await tester.tap(find.text('关闭'));
      await tester.pump(const Duration(milliseconds: 300));
    });

    testWidgets('到时自动关闭并回调', (tester) async {
      var ended = false;
      await tester.pumpWidget(
        wrap(
          TMessage(
            content: '自动关闭',
            duration: const Duration(milliseconds: 100),
            onDurationEnd: () => ended = true,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 300));
      expect(ended, isTrue);
    });

    testWidgets('默认 3 秒关闭，null 保持显示，非正数无效', (tester) async {
      await tester.pumpWidget(wrap(const TMessage(content: '默认时长')));
      await tester.pump(const Duration(milliseconds: 2999));
      expect(find.text('默认时长'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('默认时长'), findsNothing);

      await tester.pumpWidget(wrap(const SizedBox.shrink()));
      await tester.pumpWidget(
        wrap(const TMessage(content: '常驻消息', duration: null)),
      );
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('常驻消息'), findsOneWidget);
    });

    testWidgets('Theme 控制背景、形状与阴影，实例 offset 控制位置', (tester) async {
      await tester.pumpWidget(
        wrap(
          const TMessage(content: '主题', duration: null, offset: Offset(20, 40)),
          messageTheme: const TMessageThemeData(
            backgroundColor: Colors.yellow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
            elevation: 2,
          ),
        ),
      );
      await tester.pump();
      final material = tester.widget<Material>(find.byType(Material).last);
      expect(material.color, Colors.yellow);
      expect(material.elevation, 2);
      final positioned = tester.widget<AnimatedPositioned>(
        find.byType(AnimatedPositioned),
      );
      // 默认消息保留 16px 外间距，Theme 期望坐标收口到安全可视区域。
      expect(positioned.left, 16);
      expect(positioned.top, 40);
    });

    testWidgets('默认位置位于安全区和导航栏下方', (tester) async {
      await tester.pumpWidget(
        wrap(
          const TMessage(content: '默认安全位置', duration: null),
          mediaPadding: const EdgeInsets.only(top: 44),
        ),
      );
      await tester.pump();
      var positioned = tester.widget<AnimatedPositioned>(
        find.byType(AnimatedPositioned),
      );
      expect(positioned.top, 100);

      await tester.pumpWidget(
        wrap(
          const TMessage(content: '更高安全区', duration: null),
          mediaPadding: const EdgeInsets.only(top: 100),
        ),
      );
      positioned = tester.widget<AnimatedPositioned>(
        find.byType(AnimatedPositioned),
      );
      expect(positioned.top, 156);
    });

    testWidgets('显式 offset 被钳制在四侧安全可视区域内', (tester) async {
      await tester.pumpWidget(
        wrap(
          const TMessage(
            content: '安全偏移',
            duration: null,
            offset: Offset(999, 999),
          ),
          mediaSize: const Size(375, 200),
          mediaPadding: const EdgeInsets.fromLTRB(24, 44, 30, 20),
        ),
      );
      await tester.pump();

      final positioned = tester.widget<AnimatedPositioned>(
        find.byType(AnimatedPositioned),
      );
      final messageBox = tester.widget<SizedBox>(
        find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox && widget.height == 48 && widget.width == 289,
        ),
      );
      expect(messageBox.width, 289);
      expect(positioned.left, 40);
      expect(positioned.top, 132);
    });

    testWidgets('useSafeArea=false 保留绝对 offset 并应用默认水平宽度', (tester) async {
      await tester.pumpWidget(
        wrap(
          const TMessage(
            content: '关闭安全区',
            duration: null,
            offset: Offset.zero,
            useSafeArea: false,
          ),
          mediaSize: const Size(375, 200),
          mediaPadding: const EdgeInsets.fromLTRB(24, 44, 30, 20),
        ),
      );
      await tester.pump();

      final positioned = tester.widget<AnimatedPositioned>(
        find.byType(AnimatedPositioned),
      );
      expect(positioned.left, 0);
      expect(positioned.top, 0);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is SizedBox && widget.height == 48 && widget.width == 343,
        ),
        findsOneWidget,
      );
    });
  });

  group('TMessage 跑马灯', () {
    // 精确定位 marquee 的 AnimatedBuilder（位于 ClipRect 之下），
    // 避免误匹配 Scaffold 内部 floatingActionButton 的 AnimatedBuilder。
    Finder marqueeBuilder() {
      return find.descendant(
        of: find.byType(ClipRect),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is AnimatedBuilder &&
              widget.listenable is AnimationController,
        ),
      );
    }

    testWidgets('单次、循环和延迟配置均可启动', (tester) async {
      // 使用足够长的文本确保溢出，触发 marquee 滚动。
      const longText = '这是一段非常长的跑马灯消息内容，用来确保文本宽度超过容器宽度从而触发滚动动画效果';
      await tester.pumpWidget(
        wrap(
          const TMessage(
            content: longText,
            duration: null,
            marquee: TMessageMarquee(duration: Duration(milliseconds: 200)),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(marqueeBuilder(), findsWidgets);

      await tester.pumpWidget(
        wrap(
          const TMessage(
            content: longText,
            duration: null,
            marquee: TMessageMarquee(
              duration: Duration(milliseconds: 200),
              repeat: true,
              delay: Duration(milliseconds: 50),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      expect(marqueeBuilder(), findsWidgets);
      await tester.pumpWidget(wrap(const SizedBox.shrink()));
    });

    testWidgets('短文本不触发跑马灯动画', (tester) async {
      // 使用超大屏幕宽度确保文本不溢出，不依赖 CI 字体渲染环境。
      await tester.pumpWidget(
        wrap(
          const TMessage(
            content: '短文本',
            duration: null,
            marquee: TMessageMarquee(duration: Duration(milliseconds: 200)),
          ),
          mediaSize: const Size(2000, 812),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      // 文本不溢出：不应渲染 marquee 的 AnimatedBuilder。
      expect(marqueeBuilder(), findsNothing);
      // 只观察消息文字，避免把进入动画误认为跑马灯。
      final before = tester.getTopLeft(find.text('短文本')).dx;
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getTopLeft(find.text('短文本')).dx, before);
      await tester.pumpWidget(wrap(const SizedBox.shrink()));
    });

    testWidgets('系统禁用动画时不触发跑马灯', (tester) async {
      const longText = '这是一段非常长的跑马灯消息内容，用来确保文本超过容器宽度从而触发滚动动画效果';
      // 模拟系统"移除动画"设置，并在测试结束后清理。
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        wrap(
          const TMessage(
            content: longText,
            duration: null,
            marquee: TMessageMarquee(duration: Duration(milliseconds: 200)),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(marqueeBuilder(), findsNothing);
      final before = tester.getTopLeft(find.text(longText)).dx;
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getTopLeft(find.text(longText)).dx, before);
      expect(
        tester.widget<Text>(find.text(longText)).overflow,
        TextOverflow.ellipsis,
      );
      await tester.pumpWidget(wrap(const SizedBox.shrink()));
    });

    testWidgets('内容和实际宽度变化时重新判断并重新等待延迟', (tester) async {
      const shortText = '短';
      const longText = '这是需要滚动的长文字，用来验证内容和可用宽度变化后延迟与动画是否正确更新。';
      const config = TMessageMarquee(
        duration: Duration(milliseconds: 400),
        delay: Duration(milliseconds: 100),
        repeat: true,
      );
      Widget message(String text, Size size) => wrap(
        TMessage(content: text, duration: null, marquee: config),
        mediaSize: size,
      );
      await tester.pumpWidget(message(shortText, const Size(375, 812)));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpWidget(message(longText, const Size(375, 812)));
      await tester.pump();
      final start = tester.getTopLeft(find.text(longText)).dx;
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getTopLeft(find.text(longText)).dx, start);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getTopLeft(find.text(longText)).dx, lessThan(start));
      await tester.pumpWidget(message(longText, const Size(2000, 812)));
      await tester.pump();
      final wide = tester.getTopLeft(find.text(longText)).dx;
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.getTopLeft(find.text(longText)).dx, wide);
      await tester.pumpWidget(message(longText, const Size(375, 812)));
      await tester.pump();
      final restart = tester.getTopLeft(find.text(longText)).dx;
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.getTopLeft(find.text(longText)).dx, restart);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getTopLeft(find.text(longText)).dx, lessThan(restart));
      await tester.pumpWidget(wrap(const SizedBox.shrink()));
    });

    testWidgets('动画开关改变时停止、省略并重新启动', (tester) async {
      const longText = '这是一条用于验证系统动画设置动态变化的长消息文本，确保文字超过可用宽度并开始滚动。';
      const message = TMessage(
        content: longText,
        duration: null,
        marquee: TMessageMarquee(
          duration: Duration(milliseconds: 400),
          repeat: true,
        ),
      );
      await tester.pumpWidget(wrap(message));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(wrap(message));
      await tester.pump();
      expect(
        tester.widget<Text>(find.text(longText)).overflow,
        TextOverflow.ellipsis,
      );
      final stopped = tester.getTopLeft(find.text(longText)).dx;
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.getTopLeft(find.text(longText)).dx, stopped);
      tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.pumpWidget(wrap(message));
      await tester.pump();
      final resumed = tester.getTopLeft(find.text(longText)).dx;
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.getTopLeft(find.text(longText)).dx, lessThan(resumed));
      await tester.pumpWidget(wrap(const SizedBox.shrink()));
    });

    testWidgets('运行期更新 marquee 与 duration', (tester) async {
      TMessageMarquee? marquee;
      Duration? duration;
      late StateSetter setState;
      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setter) {
              setState = setter;
              return TMessage(
                content: '更新',
                marquee: marquee,
                duration: duration,
              );
            },
          ),
        ),
      );
      setState(() {
        marquee = const TMessageMarquee(
          duration: Duration(milliseconds: 300),
          delay: Duration(milliseconds: 10),
        );
        duration = const Duration(seconds: 1);
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
      expect(find.text('更新'), findsOneWidget);
      await tester.pumpWidget(wrap(const SizedBox.shrink()));
    });

    testWidgets('从 Widget 树移除后取消 duration 和 marquee 任务', (tester) async {
      var mounted = true;
      var durationEndCount = 0;
      var dismissedCount = 0;
      late StateSetter setState;
      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setter) {
              setState = setter;
              return mounted
                  ? TMessage(
                      content: '待移除',
                      duration: const Duration(milliseconds: 100),
                      marquee: const TMessageMarquee(
                        duration: Duration(milliseconds: 20),
                        delay: Duration(milliseconds: 50),
                        repeat: true,
                      ),
                      onDurationEnd: () => durationEndCount += 1,
                      onDismissed: () => dismissedCount += 1,
                    )
                  : const SizedBox.shrink();
            },
          ),
        ),
      );
      setState(() => mounted = false);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('待移除'), findsNothing);
      expect(durationEndCount, 0);
      expect(dismissedCount, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('跑马灯使用 Expanded 分配的真实宽度', (tester) async {
      const actionWidth = 32.0;
      await tester.pumpWidget(
        wrap(
          const TMessage(
            content: '这是一条需要滚动的超长消息内容，用于确保文本宽度超过分配到的容器宽度从而触发跑马灯滚动动画效果验证正确宽度计算',
            duration: null,
            marquee: TMessageMarquee(),
            action: SizedBox(width: actionWidth, child: Text('按钮')),
            showCloseButton: true,
          ),
        ),
      );
      await tester.pump();

      final clipWidth = tester.getSize(find.byType(ClipRect)).width;
      // 375 - 外间距 32 - 水平内边距 32 - 图标与间距 30
      // - action 间距与宽度 40 - 关闭按钮间距与宽度 30 = 211。
      expect(clipWidth, 211);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(wrap(const SizedBox.shrink()));
    });

    testWidgets('非循环滚动期间文字不移出可视区域', (tester) async {
      const longText = '这是一条用于验证非循环跑马灯在整个动画过程中都保持文字可见的足够长消息。';
      await tester.pumpWidget(
        wrap(
          const TMessage(
            content: longText,
            duration: null,
            marquee: TMessageMarquee(duration: Duration(milliseconds: 400)),
          ),
        ),
      );
      await tester.pump();
      final text = find.text(longText);
      final clip = find
          .ancestor(of: text, matching: find.byType(ClipRect))
          .first;
      final start = tester.getTopLeft(text).dx;
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.getRect(text).overlaps(tester.getRect(clip)), isTrue);
      }
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getTopLeft(text).dx, closeTo(start, 0.01));
      await tester.pumpWidget(wrap(const SizedBox.shrink()));
    });

    testWidgets('非循环跑马灯完成后回到起始位置', (tester) async {
      const longText = '这是一段非常长的跑马灯消息内容，用来确保文本宽度超过容器宽度从而触发滚动动画效果并验证完成后回到原位';
      await tester.pumpWidget(
        wrap(
          const TMessage(
            content: longText,
            duration: null,
            marquee: TMessageMarquee(duration: Duration(milliseconds: 200)),
          ),
        ),
      );
      await tester.pump();
      // 等待动画启动。
      await tester.pump(const Duration(milliseconds: 50));
      // 动画进行中：文本应有非零偏移。
      await tester.pump(const Duration(milliseconds: 100));
      final midTransforms = tester
          .widgetList<Transform>(find.byType(Transform))
          .where(
            (t) =>
                t.transform.getTranslation().x != 0 ||
                t.transform.getTranslation().y != 0,
          )
          .toList();
      expect(midTransforms, isNotEmpty, reason: '动画进行中应有非零偏移');

      // 等待正向动画完成 + 反向回到原位。
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      final endTransforms = tester
          .widgetList<Transform>(find.byType(Transform))
          .where(
            (t) =>
                t.transform.getTranslation().x != 0 ||
                t.transform.getTranslation().y != 0,
          )
          .toList();
      // 非循环动画结束后应回到起始位置（无非零偏移的 Transform）。
      expect(endTransforms, isEmpty, reason: '动画完成后应回到零偏移');
      await tester.pumpWidget(wrap(const SizedBox.shrink()));
    });
  });

  group('TMessage.show', () {
    testWidgets('非正数 duration 无效', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SizedBox(key: key)),
        ),
      );

      expect(
        () => TMessage.show(
          context: key.currentContext!,
          content: '无效时长',
          duration: Duration.zero,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('句柄立即关闭只完成一次销毁回调', (tester) async {
      final key = GlobalKey();
      var dismissedCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: TThemeBuilder.light(TThemeData.defaultData()),
          home: Scaffold(body: SizedBox(key: key)),
        ),
      );
      final handle = TMessage.show(
        context: key.currentContext!,
        content: 'Overlay 消息',
        duration: null,
        onDismissed: () => dismissedCount += 1,
      );
      expect(handle.isShowing, isTrue);
      await tester.pump();
      expect(handle.isShowing, isTrue);
      expect(find.text('Overlay 消息'), findsOneWidget);
      handle.dismiss();
      handle.dismiss();
      await tester.pump();
      expect(handle.isShowing, isFalse);
      expect(dismissedCount, 1);

      final next = TMessage.show(
        context: key.currentContext!,
        content: '下一条消息',
        duration: null,
      );
      await tester.pump();
      expect(dismissedCount, 1);
      next.dismiss();
      await tester.pump();
    });

    testWidgets('句柄关闭后自动关闭 Timer 不再回调', (tester) async {
      final key = GlobalKey();
      var durationEndCount = 0;
      var dismissedCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: TThemeBuilder.light(TThemeData.defaultData()),
          home: Scaffold(body: SizedBox(key: key)),
        ),
      );
      final handle = TMessage.show(
        context: key.currentContext!,
        content: '手动优先关闭',
        duration: const Duration(milliseconds: 10),
        onDurationEnd: () => durationEndCount += 1,
        onDismissed: () => dismissedCount += 1,
      );
      await tester.pump();
      handle.dismiss();
      await tester.pump(const Duration(seconds: 1));

      expect(handle.isShowing, isFalse);
      expect(durationEndCount, 0);
      expect(dismissedCount, 1);
    });

    testWidgets('保留触发子树的 ThemeExtension', (tester) async {
      final key = GlobalKey();
      final base = TThemeBuilder.light(TThemeData.defaultData());
      await tester.pumpWidget(
        MaterialApp(
          theme: base,
          home: Theme(
            data: base.mergeExtension(
              const TMessageThemeData(backgroundColor: Colors.purple),
            ),
            child: Scaffold(body: SizedBox(key: key)),
          ),
        ),
      );
      final handle = TMessage.show(
        context: key.currentContext!,
        content: '局部消息主题',
        duration: null,
      );
      await tester.pump();
      final decoratedBox = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.text('局部消息主题'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect((decoratedBox.decoration as ShapeDecoration).color, Colors.purple);
      handle.dismiss();
      await tester.pump();
    });

    testWidgets('Overlay 带操作时保留 Material 交互祖先', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: TThemeBuilder.light(TThemeData.defaultData()),
          home: Scaffold(body: SizedBox(key: key)),
        ),
      );
      final handle = TMessage.show(
        context: key.currentContext!,
        content: '带操作消息',
        duration: null,
        action: TLink(child: const Text('按钮'), onPressed: () {}),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(
        find.ancestor(of: find.text('按钮'), matching: find.byType(Material)),
        findsWidgets,
      );
      handle.dismiss();
      await tester.pump();
    });

    testWidgets('自动关闭移除 Overlay 并透传回调', (tester) async {
      final key = GlobalKey();
      var ended = false;
      var dismissed = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: TThemeBuilder.light(TThemeData.defaultData()),
          home: Scaffold(body: SizedBox(key: key)),
        ),
      );
      final handle = TMessage.show(
        context: key.currentContext!,
        content: '自动 Overlay',
        duration: const Duration(milliseconds: 50),
        onDurationEnd: () => ended = true,
        onDismissed: () => dismissed = true,
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));
      expect(handle.isShowing, isFalse);
      expect(ended, isTrue);
      expect(dismissed, isTrue);
      handle.dismiss();
      await tester.pump();
      expect(dismissed, isTrue);
    });

    testWidgets('Overlay 根节点销毁时句柄与监听一并释放', (tester) async {
      final key = GlobalKey();
      var dismissedCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: TThemeBuilder.light(TThemeData.defaultData()),
          home: Scaffold(body: SizedBox(key: key)),
        ),
      );
      final handle = TMessage.show(
        context: key.currentContext!,
        content: 'Overlay 销毁',
        duration: null,
        onDismissed: () => dismissedCount += 1,
      );
      await tester.pump();
      expect(handle.isShowing, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      expect(handle.isShowing, isFalse);
      expect(dismissedCount, 1);
      handle.dismiss();
      expect(dismissedCount, 1);
    });

    testWidgets('透传 useSafeArea=false', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(375, 812),
            padding: EdgeInsets.only(top: 44),
          ),
          child: MaterialApp(
            theme: TThemeBuilder.light(TThemeData.defaultData()),
            home: Scaffold(body: SizedBox(key: key)),
          ),
        ),
      );
      final handle = TMessage.show(
        context: key.currentContext!,
        content: 'Overlay 关闭安全区',
        duration: null,
        offset: Offset.zero,
        useSafeArea: false,
      );
      await tester.pumpAndSettle();

      final message = tester.widget<TMessage>(find.byType(TMessage));
      final positioned = tester.widget<AnimatedPositioned>(
        find.byType(AnimatedPositioned),
      );
      expect(message.useSafeArea, isFalse);
      expect(positioned.top, 0);

      handle.dismiss();
      await tester.pump();
    });

    testWidgets('默认位置的新消息替换上一条且不新增公开状态', (tester) async {
      final key = GlobalKey();
      var dismissedCount = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: TThemeBuilder.light(TThemeData.defaultData()),
          home: Scaffold(body: SizedBox(key: key)),
        ),
      );
      final first = TMessage.show(
        context: key.currentContext!,
        content: '上一条消息',
        duration: null,
        onDismissed: () => dismissedCount += 1,
      );
      final second = TMessage.show(
        context: key.currentContext!,
        content: '当前消息',
        duration: null,
      );
      await tester.pump();

      expect(first.isShowing, isFalse);
      expect(dismissedCount, 1);
      expect(second.isShowing, isTrue);
      expect(find.text('上一条消息'), findsNothing);
      expect(find.text('当前消息'), findsOneWidget);
      second.dismiss();
      await tester.pump();
      expect(dismissedCount, 1);
    });

    testWidgets('替换回调中重入 show 时最新消息保持槽位所有权', (tester) async {
      final key = GlobalKey();
      TMessageHandle? callbackHandle;
      await tester.pumpWidget(
        MaterialApp(
          theme: TThemeBuilder.light(TThemeData.defaultData()),
          home: Scaffold(body: SizedBox(key: key)),
        ),
      );
      final first = TMessage.show(
        context: key.currentContext!,
        content: '第一条',
        duration: null,
        onDismissed: () {
          callbackHandle = TMessage.show(
            context: key.currentContext!,
            content: '回调中的最新消息',
            duration: null,
          );
        },
      );
      final second = TMessage.show(
        context: key.currentContext!,
        content: '第二条',
        duration: null,
      );
      await tester.pump();

      expect(first.isShowing, isFalse);
      expect(second.isShowing, isFalse);
      expect(callbackHandle?.isShowing, isTrue);
      expect(find.text('第一条'), findsNothing);
      expect(find.text('第二条'), findsNothing);
      expect(find.text('回调中的最新消息'), findsOneWidget);

      callbackHandle?.dismiss();
      await tester.pump();
    });

    testWidgets('从 Widget 树移除会取消关闭动画及其回调', (tester) async {
      var mounted = true;
      var dismissed = false;
      late StateSetter setState;
      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setter) {
              setState = setter;
              return mounted
                  ? TMessage(
                      content: '可关闭消息',
                      duration: null,
                      showCloseButton: true,
                      onDismissed: () => dismissed = true,
                    )
                  : const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byIcon(TIcons.close));
      await tester.pump(const Duration(milliseconds: 100));
      setState(() => mounted = false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(dismissed, isFalse);
    });

    testWidgets('从 Widget 树移除后重新插入会恢复默认顶部位置', (tester) async {
      var mounted = true;
      late StateSetter setState;
      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setter) {
              setState = setter;
              return mounted
                  ? const TMessage(
                      content: '可重开消息',
                      duration: null,
                      showCloseButton: true,
                    )
                  : const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byIcon(TIcons.close));
      await tester.pumpAndSettle();
      setState(() => mounted = false);
      await tester.pump();
      setState(() => mounted = true);
      await tester.pumpAndSettle();
      expect(
        tester.widget<AnimatedPositioned>(find.byType(AnimatedPositioned)).top,
        kToolbarHeight,
      );
    });
  });

  test('ThemeData 纯函数', () {
    const base = TMessageThemeData(backgroundColor: Colors.white, elevation: 1);
    const other = TMessageThemeData(
      backgroundColor: Colors.black,
      elevation: 3,
    );
    expect(base.merge(null), same(base));
    expect(base.merge(other).elevation, 3);
    expect(base.copyWith(elevation: 2).elevation, 2);
    expect(base.lerp(other, 0.5), isA<TMessageThemeData>());
    expect(base.lerp(null, 0.5), same(base));
    expect(TMessageThemeData.lerpDouble(null, null, 0.5), isNull);
  });

  group('对齐官方 @spacer 的图标文本间距', () {
    testWidgets('带图标时图标与文本间距为 8px', (tester) async {
      await tester.pumpWidget(
        wrap(const TMessage(content: '间距', duration: null)),
      );
      await tester.pump();
      // 图标与文本之间的 SizedBox 宽度应对齐官方 @spacer = 8px。
      final messageRow = find
          .ancestor(of: find.text('间距'), matching: find.byType(Row))
          .first;
      final gap = tester.widget<SizedBox>(
        find.descendant(
          of: messageRow,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is SizedBox &&
                widget.width == 8 &&
                widget.height == null,
          ),
        ),
      );
      expect(gap.width, 8);
    });

    testWidgets('纯文字（无图标）不渲染图标且仅保留文本', (tester) async {
      await tester.pumpWidget(
        wrap(const TMessage(content: '纯文字', showIcon: false, duration: null)),
      );
      await tester.pump();
      expect(find.text('纯文字'), findsOneWidget);
      expect(find.byIcon(TIcons.error_circle_filled), findsNothing);
    });
  });

  group('多消息叠加与句柄关闭', () {
    testWidgets('多个消息使用不同偏移展示且句柄可关闭全部消息', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: TThemeBuilder.light(TThemeData.defaultData()),
          home: Scaffold(body: SizedBox(key: key)),
        ),
      );
      final handles = <TMessageHandle>[
        TMessage.show(
          context: key.currentContext!,
          content: '消息一',
          duration: null,
          offset: const Offset(16, 80),
        ),
        TMessage.show(
          context: key.currentContext!,
          content: '消息二',
          duration: null,
          offset: const Offset(16, 136),
        ),
      ];
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('消息一'), findsOneWidget);
      expect(find.text('消息二'), findsOneWidget);
      final positions = tester
          .widgetList<AnimatedPositioned>(find.byType(AnimatedPositioned))
          .map((positioned) => positioned.top)
          .toSet();
      expect(positions, containsAll(<double>{80, 136}));
      for (final handle in handles) {
        handle.dismiss();
      }
      await tester.pump();
      expect(handles.every((handle) => !handle.isShowing), isTrue);
      expect(find.text('消息一'), findsNothing);
      expect(find.text('消息二'), findsNothing);
    });
  });

  group('TMessage 声明式 Widget 树控制', () {
    testWidgets('插入与移除组件可控制消息显示', (tester) async {
      var mounted = false;
      late StateSetter setState;
      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setter) {
              setState = setter;
              return mounted
                  ? const TMessage(content: '组件调用', duration: null)
                  : const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(find.text('组件调用'), findsNothing);
      setState(() => mounted = true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('组件调用'), findsOneWidget);
      setState(() => mounted = false);
      await tester.pump();
      expect(find.text('组件调用'), findsNothing);
    });
  });
}

void _marqueeTypographyRegression() {
  for (final m3 in [false, true]) {
    for (final scale in [1.0, 1.5]) {
      for (final direction in TextDirection.values) {
        for (final bold in [false, true]) {
          testWidgets(
            'marquee resolves TD typography m3=$m3 scale=$scale $direction bold=$bold',
            (tester) async {
              const content = 'WWWWWWWWWWWWWWWWWWWW';
              await tester.pumpWidget(
                MaterialApp(
                  theme: ThemeData(
                    useMaterial3: m3,
                    extensions: [
                      TThemeData.defaultData(),
                      const TTextThemeData(
                        textStyle: TextStyle(letterSpacing: 8),
                      ),
                    ],
                  ),
                  home: MediaQuery(
                    data: MediaQueryData(
                      textScaler: TextScaler.linear(scale),
                      boldText: bold,
                    ),
                    child: Directionality(
                      textDirection: direction,
                      child: const Scaffold(
                        body: Stack(
                          children: [
                            TMessage(
                              content: content,
                              showIcon: false,
                              duration: null,
                              marquee: TMessageMarquee(
                                duration: Duration(milliseconds: 200),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 220));
              final width = tester.getSize(find.text(content)).width;
              final transform = tester.widget<Transform>(
                find
                    .byWidgetPredicate(
                      (widget) =>
                          widget is Transform &&
                          widget.transform.storage[12] < 0,
                    )
                    .first,
              );
              expect(width + transform.transform.storage[12], closeTo(0, 0.01));
              expect(
                tester.widget<Text>(find.text(content)).style!.letterSpacing,
                8,
              );
              await tester.pumpWidget(const SizedBox());
            },
          );
        }
      }
    }
  }
}
