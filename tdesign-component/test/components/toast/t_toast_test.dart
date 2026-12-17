import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdesign_flutter/src/components/loading/t_circle_indicator.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../helpers/text_layout_assertions.dart';

/// TToast Widget 测试
///
/// E 类控制：`showText()` / `showIconText()` 调用即显；不调即不显。
/// 覆盖文本 Toast、图标 Toast、自定义样式、duration。
///
/// 注意：Widget 测试中 Timer 由 FakeAsync 接管，直接调用 show 方法后
/// 用 `tester.pump(Duration)` 推进假时钟即可触发 Toast 显示/自动消失，
/// 避免 `runAsync` + `pumpAndSettle` 在 Windows/WSL 跨平台时序不一致导致失败。
void expectToastCenter(WidgetTester tester, Finder content, double fraction) {
  final layout = find
      .ancestor(of: content, matching: find.byType(CustomSingleChildLayout))
      .first;
  final widget = tester.widget<CustomSingleChildLayout>(layout);
  final overlayRect = tester.getRect(layout);
  final center = tester.getCenter(find.byWidget(widget.child!));
  expect(center.dx, closeTo(overlayRect.center.dx, 0.01));
  expect(
    center.dy,
    closeTo(overlayRect.top + overlayRect.height * fraction, 0.01),
  );
}

void main() {
  for (final painted in [false, true]) {
    testWidgets('obscured Toast releases owner and long timer painted=$painted', (
      tester,
    ) async {
      late BuildContext anchor;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              anchor = context;
              return const SizedBox();
            },
          ),
        ),
      );
      TToast.showText(
        'obscured toast',
        context: anchor,
        duration: const Duration(hours: 1),
      );
      if (painted) {
        await tester.pump();
      }
      final cover = OverlayEntry(
        opaque: true,
        builder: (_) => const ColoredBox(color: Colors.white),
      );
      Overlay.of(anchor).insert(cover);
      await tester.pump();
      expect(find.text('obscured toast'), findsNothing);
      // The initial post-frame check has run while the owner was alive.
      await tester.pumpWidget(const SizedBox());
      cover.remove();
      cover.dispose();
      // Do not dismissAll or advance the timeout: the framework must find no pending timer.
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'obscured Toast keeps original content State and duration rules',
    (tester) async {
      late BuildContext anchor;
      var mounts = 0;
      var disposals = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              anchor = context;
              return const SizedBox();
            },
          ),
        ),
      );
      TToast.showText(
        null,
        context: anchor,
        duration: Duration.zero,
        customWidget: _ToastContentLifecycleProbe(
          onMount: () => mounts++,
          onDispose: () => disposals++,
        ),
      );
      await tester.pump();
      expect(mounts, 1);
      final cover = OverlayEntry(
        opaque: true,
        builder: (_) => const ColoredBox(color: Colors.white),
      );
      Overlay.of(anchor).insert(cover);
      await tester.pump();
      expect(
        disposals,
        1,
        reason: 'The content Entry must not gain maintainState.',
      );
      await tester.pump(const Duration(seconds: 10));
      cover.remove();
      cover.dispose();
      await tester.pump();
      expect(mounts, 2);
      expect(find.text('content lifecycle'), findsOneWidget);
      TToast.dismissAll();
      await tester.pump();
      expect(disposals, 2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('obscured Toast still expires while its Overlay stays alive', (
    tester,
  ) async {
    late BuildContext anchor;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            anchor = context;
            return const SizedBox();
          },
        ),
      ),
    );
    TToast.showText(
      'expires behind cover',
      context: anchor,
      duration: const Duration(milliseconds: 100),
    );
    await tester.pump();
    final cover = OverlayEntry(
      opaque: true,
      builder: (_) => const ColoredBox(color: Colors.white),
    );
    Overlay.of(anchor).insert(cover);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 200));
    cover.remove();
    cover.dispose();
    await tester.pump();
    expect(find.text('expires behind cover'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('obscured old Toast cannot remove a same-ID replacement', (
    tester,
  ) async {
    late BuildContext anchor;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            anchor = context;
            return const SizedBox();
          },
        ),
      ),
    );
    TToast.showText(
      'old obscured',
      context: anchor,
      toastId: 'shared',
      duration: const Duration(milliseconds: 100),
    );
    await tester.pump();
    final cover = OverlayEntry(
      opaque: true,
      builder: (_) => const ColoredBox(color: Colors.white),
    );
    Overlay.of(anchor).insert(cover);
    await tester.pump();
    TToast.showText(
      'new visible',
      context: anchor,
      toastId: 'shared',
      duration: Duration.zero,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('new visible'), findsOneWidget);
    cover.remove();
    cover.dispose();
    TToast.dismissToast('shared');
    await tester.pump();
    expect(find.text('new visible'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final painted in [false, true]) {
    testWidgets('Toast owner unmount cleanup, painted=$painted', (
      tester,
    ) async {
      late BuildContext anchor;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              anchor = context;
              return const SizedBox();
            },
          ),
        ),
      );
      TToast.showText(
        'old toast',
        context: anchor,
        toastId: 'owner',
        duration: const Duration(milliseconds: 50),
      );
      if (painted) {
        await tester.pump();
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      TToast.dismissToast('owner');
      TToast.dismissAll();
      expect(tester.takeException(), isNull);
    });
  }

  for (final loading in [false, true]) {
    for (final local in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'Toast native paragraph loading=$loading local=$local scale=$scale',
          (tester) async {
            late BuildContext host;
            const heightBehavior = TextHeightBehavior(
              applyHeightToFirstAscent: false,
            );
            await tester.pumpWidget(
              MaterialApp(
                theme: TThemeBuilder.light(TThemeData.defaultData()),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: DefaultTextStyle(
                    style: const TextStyle(fontSize: 29, color: Colors.red),
                    maxLines: 3,
                    softWrap: false,
                    overflow: TextOverflow.fade,
                    textAlign: TextAlign.end,
                    textWidthBasis: TextWidthBasis.longestLine,
                    textHeightBehavior: heightBehavior,
                    child: child!,
                  ),
                ),
                home: Scaffold(
                  body: DefaultTextStyle(
                    style: const TextStyle(fontSize: 29, color: Colors.red),
                    maxLines: 3,
                    softWrap: false,
                    overflow: TextOverflow.fade,
                    textAlign: TextAlign.end,
                    textWidthBasis: TextWidthBasis.longestLine,
                    textHeightBehavior: heightBehavior,
                    child: Builder(
                      builder: (context) {
                        host = context;
                        return const SizedBox();
                      },
                    ),
                  ),
                ),
              ),
            );
            const text = Text(
              'First line\nSecond line',
              key: Key('toast-native-paragraph'),
            );
            final custom = local
                ? const DefaultTextStyle(
                    style: TextStyle(fontSize: 21),
                    maxLines: 2,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    textWidthBasis: TextWidthBasis.longestLine,
                    textHeightBehavior: heightBehavior,
                    child: text,
                  )
                : text;
            if (loading) {
              TToast.showLoading(
                context: host,
                customWidget: custom,
                duration: Duration.zero,
              );
            } else {
              TToast.showText(
                null,
                context: host,
                customWidget: custom,
                duration: Duration.zero,
              );
            }
            await tester.pump(const Duration(milliseconds: 400));
            final rich = tester.widget<RichText>(
              find.descendant(
                of: find.byKey(const Key('toast-native-paragraph')),
                matching: find.byType(RichText),
              ),
            );
            expect(rich.maxLines, local ? 2 : 3);
            expect(rich.softWrap, local);
            expect(
              rich.overflow,
              local ? TextOverflow.ellipsis : TextOverflow.fade,
            );
            expect(rich.textAlign, local ? TextAlign.center : TextAlign.end);
            expect(rich.textWidthBasis, TextWidthBasis.longestLine);
            expect(rich.textHeightBehavior, heightBehavior);
            expect(rich.textScaler.scale(1), scale);
            expect(rich.text.style!.fontSize, local ? 21 : 14);
            expect(tester.takeException(), isNull);
            TToast.dismissAll();
            await tester.pump(const Duration(milliseconds: 400));
          },
        );
      }
    }
  }

  for (final loading in [false, true]) {
    for (final dark in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'Toast custom typography loading=$loading dark=$dark scale=$scale',
          (tester) async {
            TextStyle? defaults;
            for (final variant in [
              'built-in',
              'Text',
              'TText',
              'Row',
              'Padding',
              'Builder',
              'partial',
              'explicit',
              'local',
              'paragraph',
            ]) {
              late BuildContext host;
              await tester.pumpWidget(
                MaterialApp(
                  theme: dark
                      ? TThemeBuilder.dark(TThemeData.defaultData())
                      : TThemeBuilder.light(TThemeData.defaultData()),
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(scale)),
                    child: child!,
                  ),
                  home: Scaffold(
                    body: DefaultTextStyle(
                      style: const TextStyle(fontSize: 32, color: Colors.red),
                      child: Builder(
                        builder: (context) {
                          host = context;
                          return const SizedBox();
                        },
                      ),
                    ),
                  ),
                ),
              );
              const label = TText('Slot');
              final custom = switch (variant) {
                'built-in' => null,
                'Text' => const Text('Slot'),
                'Row' => const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [label],
                ),
                'Padding' => const Padding(
                  padding: EdgeInsets.all(3),
                  child: label,
                ),
                'Builder' => Builder(builder: (_) => label),
                'partial' => const TText(
                  'Slot',
                  style: TextStyle(color: Colors.orange),
                ),
                'explicit' => const TText(
                  'Slot',
                  style: TextStyle(
                    fontSize: 23,
                    height: 1.3,
                    color: Colors.pink,
                  ),
                ),
                'local' => Builder(
                  builder: (context) => Theme(
                    data: Theme.of(context).mergeExtension(
                      (Theme.of(context).extension<TTextThemeData>() ??
                              const TTextThemeData())
                          .copyWith(
                            textStyle: const TextStyle(
                              fontSize: 21,
                              height: 1.2,
                              color: Colors.orange,
                            ),
                          ),
                    ),
                    child: label,
                  ),
                ),
                'paragraph' => const TText(
                  'Slot',
                  maxLines: 2,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                ),
                _ => label,
              };
              if (loading) {
                TToast.showLoading(
                  context: host,
                  text: 'Slot',
                  customWidget: custom,
                  duration: Duration.zero,
                );
              } else {
                TToast.showText(
                  'Slot',
                  context: host,
                  customWidget: custom,
                  duration: Duration.zero,
                );
              }
              await tester.pump(const Duration(milliseconds: 400));
              final rich = tester.widget<RichText>(
                find.descendant(
                  of: find.text('Slot'),
                  matching: find.byType(RichText),
                ),
              );
              final actual = rich.text.style!;
              if (variant == 'built-in') {
                defaults = actual;
                expect(actual.fontSize, 14);
              } else if (variant == 'local') {
                expect(actual.fontSize, 21);
                expect(actual.height, 1.2);
                expect(actual.color, Colors.orange);
              } else if (variant == 'explicit') {
                expect(actual.fontSize, 23);
                expect(actual.height, 1.3);
                expect(actual.color, Colors.pink);
              } else {
                expect(actual.fontSize, defaults!.fontSize, reason: variant);
                expect(actual.height, defaults.height, reason: variant);
                expect(actual.fontWeight, defaults.fontWeight, reason: variant);
                expect(
                  actual.color,
                  variant == 'partial' ? Colors.orange : defaults.color,
                  reason: variant,
                );
                if (variant == 'paragraph') {
                  expect(rich.maxLines, 2);
                  expect(rich.overflow, TextOverflow.fade);
                  expect(rich.softWrap, false);
                } else {
                  // Component typography is shared, not the built-in line limit.
                  expect(rich.maxLines, isNull);
                }
              }
              expect(rich.textScaler.scale(10), 10 * scale);
              expect(tester.takeException(), isNull);
              TToast.dismissAll();
              await tester.pump(const Duration(milliseconds: 400));
            }
          },
        );
      }
    }

    testWidgets(
      'Toast component and instance textStyle reach custom content loading=$loading',
      (tester) async {
        late BuildContext host;
        await tester.pumpWidget(
          MaterialApp(
            theme: TThemeBuilder.light(TThemeData.defaultData()).mergeExtension(
              const TToastThemeData(
                textStyle: TextStyle(fontSize: 18, color: Colors.purple),
              ),
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  host = context;
                  return const SizedBox();
                },
              ),
            ),
          ),
        );
        for (final instance in [false, true]) {
          if (loading) {
            TToast.showLoading(
              context: host,
              text: 'Slot',
              customWidget: const TText('Slot'),
              duration: Duration.zero,
              textStyle: instance
                  ? const TextStyle(fontSize: 20, color: Colors.green)
                  : null,
            );
          } else {
            TToast.showText(
              'Slot',
              context: host,
              customWidget: const TText('Slot'),
              duration: Duration.zero,
              textStyle: instance
                  ? const TextStyle(fontSize: 20, color: Colors.green)
                  : null,
            );
          }
          await tester.pump(const Duration(milliseconds: 400));
          final rich = tester.widget<RichText>(
            find.descendant(
              of: find.text('Slot'),
              matching: find.byType(RichText),
            ),
          );
          expect(rich.text.style!.fontSize, instance ? 20 : 18);
          expect(
            rich.text.style!.color,
            instance ? Colors.green : Colors.purple,
          );
          expect(tester.takeException(), isNull);
          TToast.dismissAll();
          await tester.pump(const Duration(milliseconds: 400));
        }
      },
    );
  }

  for (final dark in [false, true]) {
    for (final kind in ['row', 'column', 'loading', 'loadingOnly']) {
      testWidgets('Toast $kind 图标实时尺寸与显式优先 dark=$dark', (tester) async {
        final base = TThemeData.defaultData();
        final tokens = ValueNotifier(dark ? base.dark! : base);
        final component = ValueNotifier<TToastThemeData?>(null);
        await tester.pumpWidget(
          ValueListenableBuilder<TThemeData>(
            valueListenable: tokens,
            builder: (_, token, _) => ValueListenableBuilder<TToastThemeData?>(
              valueListenable: component,
              builder: (_, config, _) => MaterialApp(
                themeAnimationDuration: Duration.zero,
                theme:
                    (dark
                            ? TThemeBuilder.dark(token)
                            : TThemeBuilder.light(token))
                        .copyWith(extensions: [token, ?config]),
                home: const Scaffold(
                  body: SizedBox(key: ValueKey('fixed-toast-host')),
                ),
              ),
            ),
          ),
        );
        void show() {
          final context = tester.element(
            find.byKey(const ValueKey('fixed-toast-host')),
          );
          if (kind == 'row' || kind == 'column') {
            TToast.showIconText(
              '尺寸',
              icon: Icons.info,
              context: context,
              duration: Duration.zero,
              direction: kind == 'row'
                  ? IconTextDirection.horizontal
                  : IconTextDirection.vertical,
            );
          } else if (kind == 'loading') {
            TToast.showLoading(context: context);
          } else {
            TToast.showLoadingWithoutText(context: context);
          }
        }

        double size() => kind == 'row' || kind == 'column'
            ? tester.widget<Icon>(find.byIcon(Icons.info)).size!
            : tester
                  .widget<TCircleIndicator>(find.byType(TCircleIndicator))
                  .size;
        show();
        await tester.pump();
        final initial = kind == 'row' ? 24.0 : 32.0;
        final key = kind == 'row' ? 'size8' : 'size10';
        expect(size(), initial);
        tokens.value = tokens.value.copyWith(
          sizeMap: {...tokens.value.sizeMap, 'size16': 73},
        );
        await tester.pump();
        expect(size(), initial);
        tokens.value = tokens.value.copyWith(
          sizeMap: {...tokens.value.sizeMap, key: initial + 2},
        );
        await tester.pump();
        expect(size(), initial + 2);
        TToast.dismissAll();
        await tester.pump(const Duration(seconds: 1));
        component.value = const TToastThemeData(iconSize: 13);
        await tester.pump();
        show();
        await tester.pump();
        expect(size(), 13);
        TToast.dismissAll();
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpWidget(const SizedBox());
        tokens.dispose();
        component.dispose();
        expect(tester.takeException(), isNull);
      });
    }
  }

  /// 用 TTheme 包裹以提供基础 Token，含可定位的 Key 节点
  ThemeData fullTheme({TToastThemeData? toastTheme}) {
    var theme = TThemeBuilder.light(TThemeData.defaultData());
    if (toastTheme != null) {
      theme = theme.mergeExtension(toastTheme);
    }
    return theme;
  }

  Widget wrapWithTheme({TextScaler textScaler = TextScaler.noScaling}) {
    return MaterialApp(
      theme: fullTheme(),
      home: MediaQuery(
        data: MediaQueryData(textScaler: textScaler),
        child: Scaffold(
          body: Center(
            child: Builder(
              key: const Key('toast_host'),
              builder: (_) => const SizedBox(),
            ),
          ),
        ),
      ),
    );
  }

  /// 辅助：显示 Toast 并推进一帧渲染。
  /// 注意：Widget 测试中 Timer 由 FakeAsync 接管，无需 runAsync，
  /// 用 pump(Duration) 即可推进定时器，避免 pumpAndSettle 因
  /// hasTimersPending 在跨平台（Windows/WSL）上表现不一致而失败。
  Future<void> showToastAndPump(
    WidgetTester tester,
    void Function(BuildContext) show, {
    Duration wait = const Duration(milliseconds: 50),
  }) async {
    final context = tester.element(find.byKey(const Key('toast_host')));
    show(context);
    await tester.pump(wait);
  }

  Finder toastBoxFinder(String text) => find.ancestor(
    of: find.text(text),
    matching: find.byWidgetPredicate(
      (widget) => widget is Container && widget.decoration is BoxDecoration,
    ),
  );

  /// 辅助：推进足够时间让 Toast 自动消失（duration + dispose 延迟）。
  Future<void> waitForDismiss(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
  }

  // ============================================================
  // E 类控制：showText 调用即显
  // ============================================================
  testWidgets('文本 Toast 的 LR/xl 与 TB/l 独立响应且组件 padding 优先', (tester) async {
    final tokens = ValueNotifier(TThemeData.defaultData());
    final component = ValueNotifier<TToastThemeData?>(null);
    await tester.pumpWidget(
      ValueListenableBuilder<TThemeData>(
        valueListenable: tokens,
        builder: (context, token, child) =>
            ValueListenableBuilder<TToastThemeData?>(
              valueListenable: component,
              builder: (context, custom, child) => MaterialApp(
                themeAnimationDuration: Duration.zero,
                theme: TThemeBuilder.light(
                  token,
                ).copyWith(extensions: [token, ?custom]),
                home: Scaffold(
                  body: Builder(
                    key: const Key('toast_host'),
                    builder: (_) => const SizedBox(),
                  ),
                ),
              ),
            ),
      ),
    );
    TToast.showText(
      '设计内边距',
      context: tester.element(find.byKey(const Key('toast_host'))),
      duration: Duration.zero,
    );
    await tester.pump();
    EdgeInsetsGeometry? padding() =>
        tester.widget<Container>(toastBoxFinder('设计内边距')).padding;
    expect(padding(), const EdgeInsets.symmetric(horizontal: 24, vertical: 16));
    tokens.value = tokens.value.copyWith(sizeMap: {'size8': 30});
    await tester.pumpAndSettle();
    expect(padding(), const EdgeInsets.symmetric(horizontal: 30, vertical: 16));
    tokens.value = tokens.value.copyWith(sizeMap: {'size6': 20, 'size9': 90});
    await tester.pumpAndSettle();
    expect(padding(), const EdgeInsets.symmetric(horizontal: 30, vertical: 20));
    // Reopen under a local component theme to exercise capture priority.
    TToast.dismissAll();
    component.value = const TToastThemeData(padding: EdgeInsets.all(7));
    await tester.pumpAndSettle();
    TToast.showText(
      '设计内边距',
      context: tester.element(find.byKey(const Key('toast_host'))),
      duration: Duration.zero,
    );
    await tester.pump();
    expect(padding(), const EdgeInsets.all(7));
    TToast.dismissAll();
    await tester.pumpWidget(const SizedBox());
    tokens.dispose();
    component.dispose();
  });

  group('overlay pointer contract', () {
    for (final showOverlay in [false, true]) {
      for (final preventScrollThrough in [false, true]) {
        testWidgets(
          'showOverlay=$showOverlay preventScrollThrough=$preventScrollThrough',
          (tester) async {
            var taps = 0;
            late BuildContext context;
            addTearDown(TToast.dismissAll);
            await tester.pumpWidget(
              MaterialApp(
                home: Scaffold(
                  body: Builder(
                    builder: (value) {
                      context = value;
                      return Align(
                        alignment: Alignment.topLeft,
                        child: TextButton(
                          onPressed: () => taps++,
                          child: const Text('target'),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
            TToast.showText(
              'message',
              context: context,
              duration: const Duration(seconds: 5),
              overlay: TOverlayConfig(
                showOverlay: showOverlay,
                preventScrollThrough: preventScrollThrough,
              ),
            );
            await tester.pump();
            await tester.tapAt(tester.getCenter(find.text('target')));
            expect(taps, preventScrollThrough ? 0 : 1);
            TToast.dismissAll();
            await tester.pump();
            await tester.tap(find.text('target'));
            expect(taps, preventScrollThrough ? 1 : 2);
          },
        );
      }
    }
  });

  group('duration contract', () {
    for (final duration in [Duration.zero, const Duration(milliseconds: -1)]) {
      testWidgets('$duration keeps every Toast kind until dismissed', (
        tester,
      ) async {
        await tester.pumpWidget(wrapWithTheme());
        final context = tester.element(find.byKey(const Key('toast_host')));
        final ids = [
          TToast.showText(
            'persistent text',
            context: context,
            duration: duration,
            toastId: 'text',
          ),
          TToast.showIconText(
            'persistent icon',
            context: context,
            duration: duration,
            toastId: 'icon',
          ),
          TToast.showSuccess(
            'persistent success',
            context: context,
            duration: duration,
            toastId: 'success',
          ),
          TToast.showWarning(
            'persistent warning',
            context: context,
            duration: duration,
            toastId: 'warning',
          ),
          TToast.showFail(
            'persistent error',
            context: context,
            duration: duration,
            toastId: 'error',
          ),
          TToast.showLoading(
            text: 'persistent loading',
            context: context,
            duration: duration,
            toastId: 'loading',
          ),
          TToast.showLoadingWithoutText(
            context: context,
            duration: duration,
            toastId: 'loading-only',
          ),
        ];
        await tester.pump();
        await tester.pump(const Duration(seconds: 10));
        expect(find.textContaining('persistent'), findsNWidgets(6));
        expect(find.byType(TCircleIndicator), findsNWidgets(2));
        for (final id in ids) {
          TToast.dismissToast(id);
        }
        await tester.pump();
        expect(find.textContaining('persistent'), findsNothing);
        expect(find.byType(TCircleIndicator), findsNothing);
      });
    }
    for (final withText in [false, true]) {
      testWidgets('loading withText=$withText defaults to 2000ms', (
        tester,
      ) async {
        await tester.pumpWidget(wrapWithTheme());
        final context = tester.element(find.byKey(const Key('toast_host')));
        if (withText) {
          TToast.showLoading(context: context, text: 'timed loading');
        } else {
          TToast.showLoadingWithoutText(context: context);
        }
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1999));
        expect(find.byType(TCircleIndicator), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.byType(TCircleIndicator), findsNothing);
      });
    }
  });

  group('background scrolling contract', () {
    for (final showOverlay in [false, true]) {
      for (final preventScrollThrough in [false, true]) {
        testWidgets(
          'mask=$showOverlay block=$preventScrollThrough blocks drag and wheel',
          (tester) async {
            final controller = ScrollController();
            addTearDown(controller.dispose);
            addTearDown(TToast.dismissAll);
            late BuildContext context;
            await tester.pumpWidget(
              MaterialApp(
                home: Scaffold(
                  body: Builder(
                    builder: (value) {
                      context = value;
                      return ListView.builder(
                        controller: controller,
                        itemExtent: 60,
                        itemCount: 100,
                        itemBuilder: (_, index) => Text('row $index'),
                      );
                    },
                  ),
                ),
              ),
            );
            TToast.showText(
              'scroll blocker',
              context: context,
              duration: Duration.zero,
              overlay: TOverlayConfig(
                showOverlay: showOverlay,
                preventScrollThrough: preventScrollThrough,
              ),
            );
            await tester.pump();
            const point = Offset(40, 200);
            await tester.dragFrom(point, const Offset(0, -150));
            await tester.pumpAndSettle();
            expect(
              controller.offset,
              preventScrollThrough ? 0 : greaterThan(0),
            );
            controller.jumpTo(0);
            await tester.sendEventToBinding(
              const PointerScrollEvent(
                position: point,
                scrollDelta: Offset(0, 100),
              ),
            );
            await tester.pumpAndSettle();
            expect(
              controller.offset,
              preventScrollThrough ? 0 : greaterThan(0),
            );
            TToast.dismissAll();
            await tester.pump();
            controller.jumpTo(0);
            await tester.dragFrom(point, const Offset(0, -150));
            await tester.pumpAndSettle();
            expect(controller.offset, greaterThan(0));
            controller.jumpTo(0);
            await tester.sendEventToBinding(
              const PointerScrollEvent(
                position: point,
                scrollDelta: Offset(0, 100),
              ),
            );
            await tester.pumpAndSettle();
            expect(controller.offset, greaterThan(0));
          },
        );
      }
    }
    testWidgets('blocking background preserves custom Toast interactions', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(wrapWithTheme());
      final context = tester.element(find.byKey(const Key('toast_host')));
      TToast.showText(
        null,
        context: context,
        duration: Duration.zero,
        overlay: const TOverlayConfig(preventScrollThrough: true),
        customWidget: TextButton(
          onPressed: () => taps++,
          child: const Text('toast action'),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('toast action'));
      expect(taps, 1);
      TToast.dismissAll();
      await tester.pump();
    });
  });

  for (final height in [20.0, 150.0]) {
    for (final placement in TToastPlacement.values) {
      testWidgets('$placement has exact center for content height=$height', (
        tester,
      ) async {
        await tester.pumpWidget(wrapWithTheme());
        final context = tester.element(find.byKey(const Key('toast_host')));
        TToast.showText(
          null,
          context: context,
          duration: Duration.zero,
          placement: placement,
          customWidget: SizedBox(
            width: 100,
            height: height,
            child: const Text('geometry'),
          ),
        );
        await tester.pump();
        final fraction = {
          TToastPlacement.top: 0.25,
          TToastPlacement.middle: 0.45,
          TToastPlacement.bottom: 0.75,
        }[placement]!;
        expectToastCenter(tester, find.text('geometry'), fraction);
        TToast.dismissAll();
        await tester.pump();
      });
    }
  }

  group('TToast E 类控制（showText）', () {
    testWidgets('showText 调用后 Toast 出现', (tester) async {
      await tester.pumpWidget(wrapWithTheme());

      await showToastAndPump(tester, (context) {
        TToast.showText(
          '提示消息',
          context: context,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('提示消息'), findsOneWidget);

      await waitForDismiss(tester);
    });

    testWidgets('保留触发子树的 ThemeExtension', (tester) async {
      final base = fullTheme();
      await tester.pumpWidget(
        MaterialApp(
          theme: base,
          home: Theme(
            data: base.mergeExtension(
              const TToastThemeData(backgroundColor: Colors.purple),
            ),
            child: const Scaffold(body: SizedBox(key: Key('local_toast_host'))),
          ),
        ),
      );
      final context = tester.element(find.byKey(const Key('local_toast_host')));
      TToast.showText(
        '局部 Toast 主题',
        context: context,
        duration: const Duration(milliseconds: 100),
      );
      await tester.pump();
      final box = tester.widget<Container>(toastBoxFinder('局部 Toast 主题').first);
      expect((box.decoration! as BoxDecoration).color, Colors.purple);
      await waitForDismiss(tester);
    });

    testWidgets('不调用 showText 时不显示 Toast', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      expect(find.byType(TToast), findsNothing);
    });
  });

  // ============================================================
  // showIconText 带图标
  // ============================================================
  group('TToast showIconText 带图标', () {
    testWidgets('showIconText 显示文本和图标', (tester) async {
      await tester.pumpWidget(wrapWithTheme());

      await showToastAndPump(tester, (context) {
        TToast.showIconText(
          '成功',
          icon: Icons.check_circle,
          context: context,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('成功'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      await waitForDismiss(tester);
    });

    testWidgets('showIconText vertical 竖向排列', (tester) async {
      await tester.pumpWidget(wrapWithTheme());

      await showToastAndPump(tester, (context) {
        TToast.showIconText(
          '竖向',
          icon: Icons.info,
          direction: IconTextDirection.vertical,
          context: context,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('竖向'), findsOneWidget);

      await waitForDismiss(tester);
    });

    testWidgets('showIconText horizontal 横向排列', (tester) async {
      await tester.pumpWidget(wrapWithTheme());

      await showToastAndPump(tester, (context) {
        TToast.showIconText(
          '横向',
          icon: Icons.warning,
          direction: IconTextDirection.horizontal,
          context: context,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('横向'), findsOneWidget);

      await waitForDismiss(tester);
    });
  });

  group('TToast 默认样式契约', () {
    testWidgets('showText 默认前景色和文本布局来自 token', (tester) async {
      final token = TThemeData.defaultData();
      await tester.pumpWidget(wrapWithTheme());

      await showToastAndPump(tester, (context) {
        TToast.showText(
          '默认文本',
          context: context,
          duration: const Duration(milliseconds: 100),
        );
      });

      final text = tester.widget<Text>(find.text('默认文本'));
      expect(text.style?.color, token.textColorAnti);
      expect(text.style?.fontSize, token.fontBodyMedium?.size);
      expect(text.style?.height, token.fontBodyMedium?.height);
      expect(text.maxLines, 3);
      expect(text.overflow, TextOverflow.ellipsis);

      final box = tester.widget<Container>(toastBoxFinder('默认文本'));
      final decoration = box.decoration! as BoxDecoration;
      expect(decoration.color, token.fontGray2);

      await waitForDismiss(tester);
    });

    testWidgets('showIconText 默认图标和文本前景色来自 token', (tester) async {
      final token = TThemeData.defaultData();
      await tester.pumpWidget(wrapWithTheme());

      await showToastAndPump(tester, (context) {
        TToast.showIconText(
          '默认图标',
          icon: Icons.info,
          context: context,
          duration: const Duration(milliseconds: 100),
        );
      });

      final icon = tester.widget<Icon>(find.byIcon(Icons.info));
      final text = tester.widget<Text>(find.text('默认图标'));
      expect(icon.color, token.textColorAnti);
      expect(icon.size, 24);
      expect(text.style?.color, token.textColorAnti);
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);

      await waitForDismiss(tester);
    });

    testWidgets('showLoading 默认指示器和文本前景色来自 token', (tester) async {
      final token = TThemeData.defaultData();
      await tester.pumpWidget(wrapWithTheme());
      final context = tester.element(find.byKey(const Key('toast_host')));

      final id = TToast.showLoading(context: context, text: '默认加载');
      await tester.pump();

      final indicator = tester.widget<TCircleIndicator>(
        find.byType(TCircleIndicator),
      );
      final text = tester.widget<Text>(find.text('默认加载'));
      expect(indicator.color, token.textColorAnti);
      expect(indicator.size, 32);
      expect(text.style?.color, token.textColorAnti);
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);

      TToast.dismissToast(id);
      await tester.pump();
    });
  });

  group('图文 Toast 换行', () {
    const longMessage =
        'Please check your connection and try again later. '
        'Your changes have not been saved.';
    const textStyle = TextStyle(
      fontFamily: 'Ahem',
      fontSize: 14,
      height: 22 / 14,
    );

    Future<void> pumpHost(
      WidgetTester tester, {
      required double width,
      required double scale,
      double height = 560,
    }) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, height);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        MaterialApp(
          theme: fullTheme(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const Scaffold(body: SizedBox(key: Key('toast_host'))),
        ),
      );
    }

    int visibleLines(
      WidgetTester tester,
      String message, {
      bool ellipsized = false,
    }) {
      final paragraph = expectTextFits(
        tester,
        message,
        container: toastBoxFinder(message),
        ellipsized: ellipsized,
      );
      return paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: message.length),
          )
          .map((box) => box.top)
          .toSet()
          .length;
    }

    void expectInsideOverlay(WidgetTester tester, String message) {
      final layout = find
          .ancestor(
            of: find.text(message),
            matching: find.byType(CustomSingleChildLayout),
          )
          .first;
      final bounds = tester.getRect(layout);
      for (final rect in [
        tester.getRect(toastBoxFinder(message)),
        tester.getRect(find.text(message)),
      ]) {
        expect(rect.left, greaterThanOrEqualTo(bounds.left - 0.01));
        expect(rect.right, lessThanOrEqualTo(bounds.right + 0.01));
        expect(rect.top, greaterThanOrEqualTo(bounds.top - 0.01));
        expect(rect.bottom, lessThanOrEqualTo(bounds.bottom + 0.01));
      }
      expect(tester.takeException(), isNull);
    }

    for (final direction in IconTextDirection.values) {
      for (final scale in [1.0, 2.0, 3.0]) {
        testWidgets('default remains one line $direction $scale', (
          tester,
        ) async {
          await pumpHost(tester, width: 320, height: 320, scale: scale);
          Size? defaultSize;
          for (final maxLines in [null, 1]) {
            await showToastAndPump(tester, (context) {
              TToast.showFail(
                longMessage,
                context: context,
                direction: direction,
                maxLines: maxLines,
                textStyle: textStyle,
                duration: const Duration(milliseconds: 100),
              );
            });
            final label = tester.widget<Text>(find.text(longMessage));
            expect(label.maxLines, 1);
            expect(label.overflow, TextOverflow.ellipsis);
            expect(visibleLines(tester, longMessage, ellipsized: true), 1);
            final size = tester.getSize(toastBoxFinder(longMessage));
            if (defaultSize != null) {
              expect(size, defaultSize);
            }
            defaultSize = size;
            expectInsideOverlay(tester, longMessage);
            await waitForDismiss(tester);
          }
        });
      }
    }

    const fourLines = 'A\nB\nC\nD';
    for (final direction in IconTextDirection.values) {
      for (final placement in TToastPlacement.values) {
        for (final scale in [1.0, 2.0, 3.0]) {
          for (final width in [160.0, 640.0]) {
            testWidgets(
              'multiline Toast stays inside short overlay $direction $placement $scale $width',
              (tester) async {
                await pumpHost(
                  tester,
                  width: width,
                  scale: scale,
                  height: direction == IconTextDirection.horizontal ? 320 : 400,
                );
                await showToastAndPump(tester, (context) {
                  TToast.showFail(
                    fourLines,
                    context: context,
                    direction: direction,
                    placement: placement,
                    maxLines: 4,
                    textStyle: textStyle,
                    duration: const Duration(milliseconds: 100),
                  );
                });
                expectInsideOverlay(tester, fourLines);
                expect(visibleLines(tester, fourLines), 4);
                final paragraph = tester.renderObject<RenderParagraph>(
                  find.descendant(
                    of: find.text(fourLines),
                    matching: find.byType(RichText),
                  ),
                );
                expect(paragraph.textScaler.scale(14), 14 * scale);
                expect(find.byType(FittedBox), findsNothing);
                await waitForDismiss(tester);
              },
            );
          }
          testWidgets(
            'multiline Toast preserves preferred position $direction $placement $scale',
            (tester) async {
              await pumpHost(tester, width: 640, height: 1000, scale: scale);
              await showToastAndPump(tester, (context) {
                TToast.showFail(
                  fourLines,
                  context: context,
                  direction: direction,
                  placement: placement,
                  maxLines: 4,
                  textStyle: textStyle,
                  duration: const Duration(milliseconds: 100),
                );
              });
              final fraction = switch (placement) {
                TToastPlacement.top => 0.25,
                TToastPlacement.middle => 0.45,
                TToastPlacement.bottom => 0.75,
              };
              expectToastCenter(tester, find.text(fourLines), fraction);
              expectInsideOverlay(tester, fourLines);
              await waitForDismiss(tester);
            },
          );
        }
      }
    }
    for (final placement in TToastPlacement.values) {
      testWidgets('multiline Toast follows overlay resize $placement', (
        tester,
      ) async {
        await pumpHost(tester, width: 640, height: 1000, scale: 3);
        await showToastAndPump(tester, (context) {
          TToast.showFail(
            fourLines,
            context: context,
            placement: placement,
            maxLines: 4,
            textStyle: textStyle,
            duration: Duration.zero,
          );
        });
        for (final height in [320.0, 1000.0, 320.0]) {
          tester.view.physicalSize = Size(640, height);
          await tester.pump();
          expectInsideOverlay(tester, fourLines);
          expect(visibleLines(tester, fourLines), 4);
        }
        TToast.dismissAll();
        await tester.pump();
      });
    }

    for (final direction in IconTextDirection.values) {
      for (final scale in [1.0, 2.0, 3.0]) {
        testWidgets('ellipsis and bounds $direction $scale', (tester) async {
          await pumpHost(
            tester,
            width: 320,
            scale: scale,
            height: direction == IconTextDirection.horizontal ? 320 : 400,
          );
          for (final manual in [false, true]) {
            final message = manual ? fourLines : longMessage;
            final visible = manual ? 'A\nB\nC…' : message;
            await showToastAndPump(tester, (context) {
              TToast.showFail(
                message,
                context: context,
                direction: direction,
                placement: manual
                    ? TToastPlacement.top
                    : TToastPlacement.bottom,
                maxLines: 3,
                textStyle: textStyle,
                duration: const Duration(milliseconds: 100),
              );
            });
            expectInsideOverlay(tester, visible);
            expect(visibleLines(tester, visible, ellipsized: !manual), 3);
            final label = tester.widget<Text>(find.text(visible));
            expect(label.maxLines, 3);
            expect(label.overflow, TextOverflow.ellipsis);
            if (manual) {
              expect(label.semanticsLabel, message);
            }
            await waitForDismiss(tester);
          }
        });
      }
    }

    for (final direction in IconTextDirection.values) {
      testWidgets('手动换行超出上限 direction=$direction', (tester) async {
        await pumpHost(tester, width: 160, scale: 2);
        for (final (source, visible, lineCount) in [
          ('A\nB\nC\nD', 'A\nB\nC…', 3),
          ('A\r\nB\r\nC\r\nD', 'A\r\nB\r\nC…', 3),
          ('A\nB\n\nD', 'A\nB\n…', 3),
          ('AA BB\nC\nD', 'AA BB\nC…', 3),
          ('AA BB CC DD\nE', 'AA BB CC DD\nE', 3),
          ('A\nB\nC', 'A\nB\nC', 3),
          ('A\nB\nC\nD', 'A\nB\nC\nD', 4),
          ('A\nB\nC\nD\nE', 'A\nB\nC\nD…', 4),
        ]) {
          await showToastAndPump(tester, (context) {
            TToast.showFail(
              source,
              context: context,
              direction: direction,
              maxLines: lineCount,
              textStyle: textStyle,
              duration: const Duration(milliseconds: 100),
            );
          });
          final rendered = tester.widget<Text>(find.text(visible));
          if (visible != source) {
            expect(rendered.semanticsLabel, source);
            expect(visibleLines(tester, visible), lineCount);
          }
          expect(tester.takeException(), isNull);
          await waitForDismiss(tester);
        }
      });

      for (final width in [320.0, 160.0]) {
        for (final scale in [1.0, 2.0]) {
          for (final lineLimit in [2, 3, 4]) {
            testWidgets(
              '显式多行完整显示 lines=$lineLimit direction=$direction width=$width scale=$scale',
              (tester) async {
                await pumpHost(tester, width: width, scale: scale);
                await showToastAndPump(tester, (context) {
                  TToast.showFail(
                    longMessage,
                    context: context,
                    direction: direction,
                    maxLines: lineLimit,
                    textStyle: textStyle,
                    duration: const Duration(milliseconds: 100),
                  );
                });
                expect(
                  visibleLines(tester, longMessage, ellipsized: true),
                  lineLimit,
                );
                final panel = tester.getSize(toastBoxFinder(longMessage));
                expect(panel.width, lessThanOrEqualTo(width));
                expect(
                  panel.width,
                  lessThanOrEqualTo(
                    direction == IconTextDirection.horizontal ? 185 : 136,
                  ),
                );
                expect(tester.takeException(), isNull);
                await waitForDismiss(tester);
              },
            );
          }
        }
      }

      testWidgets('单行覆盖和短文案 direction=$direction', (tester) async {
        await pumpHost(tester, width: 320, scale: 1);
        Future<void> show(String message, {int? maxLines}) {
          return showToastAndPump(tester, (context) {
            TToast.showIconText(
              message,
              icon: Icons.info,
              context: context,
              direction: direction,
              maxLines: maxLines,
              textStyle: textStyle,
              duration: const Duration(milliseconds: 100),
            );
          });
        }

        await show(longMessage, maxLines: 1);
        expect(visibleLines(tester, longMessage, ellipsized: true), 1);
        await waitForDismiss(tester);

        await show(longMessage);
        expect(visibleLines(tester, longMessage, ellipsized: true), 1);
        await waitForDismiss(tester);

        const twoLineMessage = 'Try again';
        await show(twoLineMessage, maxLines: 2);
        expect(visibleLines(tester, twoLineMessage), 2);
        await waitForDismiss(tester);

        const shortMessage = 'OK';
        await show(shortMessage, maxLines: 1);
        final singleLineSize = tester.getSize(toastBoxFinder(shortMessage));
        await waitForDismiss(tester);

        await show(shortMessage);
        expect(visibleLines(tester, shortMessage), 1);
        expect(tester.getSize(toastBoxFinder(shortMessage)), singleLineSize);
        await waitForDismiss(tester);
      });
    }
  });

  // ============================================================
  // 自定义样式
  // ============================================================
  group('TToast 自定义样式', () {
    testWidgets('自定义 backgroundColor', (tester) async {
      await tester.pumpWidget(wrapWithTheme());

      await showToastAndPump(tester, (context) {
        TToast.showText(
          '背景色',
          context: context,
          backgroundColor: Colors.red,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('背景色'), findsOneWidget);

      await waitForDismiss(tester);
    });

    testWidgets('自定义 textStyle', (tester) async {
      await tester.pumpWidget(wrapWithTheme());

      await showToastAndPump(tester, (context) {
        TToast.showText(
          '样式',
          context: context,
          textStyle: const TextStyle(fontSize: 20, color: Colors.white),
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('样式'), findsOneWidget);

      await waitForDismiss(tester);
    });

    testWidgets('自定义 iconSize 和 iconColor', (tester) async {
      await tester.pumpWidget(wrapWithTheme());

      await showToastAndPump(tester, (context) {
        TToast.showIconText(
          '图标样式',
          icon: Icons.star,
          context: context,
          iconSize: 32,
          iconColor: Colors.yellow,
          duration: const Duration(milliseconds: 100),
        );
      });
      final icon = tester.widget<Icon>(find.byIcon(Icons.star));
      expect(icon.size, 32);

      await waitForDismiss(tester);
    });

    testWidgets('maxLines 限制行数', (tester) async {
      await tester.pumpWidget(wrapWithTheme());

      await showToastAndPump(tester, (context) {
        TToast.showText(
          '多行文本多行文本多行文本多行文本多行文本多行文本多行文本',
          context: context,
          maxLines: 2,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.byKey(const Key('toast_host')), findsWidgets);

      await waitForDismiss(tester);
    });

    testWidgets('theme controls radius, padding and width', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: fullTheme(
            toastTheme: const TToastThemeData(
              borderRadius: 12,
              padding: EdgeInsets.all(6),
              maxWidth: 240,
            ),
          ),
          home: Scaffold(
            body: Center(
              child: Builder(
                key: const Key('toast_host'),
                builder: (_) => const SizedBox(),
              ),
            ),
          ),
        ),
      );

      await showToastAndPump(tester, (context) {
        TToast.showText(
          '主题 toast',
          context: context,
          duration: const Duration(milliseconds: 100),
        );
      });

      final box = tester.widget<Container>(toastBoxFinder('主题 toast'));
      final decoration = box.decoration! as BoxDecoration;
      final constraints = tester
          .widget<ConstrainedBox>(
            find.ancestor(
              of: find.text('主题 toast'),
              matching: find.byType(ConstrainedBox),
            ),
          )
          .constraints;

      expect(decoration.borderRadius, BorderRadius.circular(12));
      expect(box.padding, const EdgeInsets.all(6));
      expect(constraints.maxWidth, 240);

      await waitForDismiss(tester);
    });

    testWidgets('showFail captures local width and wraps longer messages', (
      tester,
    ) async {
      const message = '提交失败，请检查网络连接后重试';
      await tester.pumpWidget(
        MaterialApp(
          theme: fullTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Theme(
                data: Theme.of(
                  context,
                ).mergeExtension(const TToastThemeData(maxWidth: 280)),
                child: Builder(
                  key: const Key('toast_host'),
                  builder: (_) => const SizedBox(),
                ),
              ),
            ),
          ),
        ),
      );

      await showToastAndPump(tester, (context) {
        TToast.showFail(
          message,
          context: context,
          maxLines: 2,
          duration: const Duration(milliseconds: 100),
        );
      });

      final text = find.text(message);
      final width = tester.getSize(toastBoxFinder(message)).width;
      expect(width, greaterThan(185));
      expect(width, lessThanOrEqualTo(280));
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: text, matching: find.byType(RichText)),
      );
      expect(paragraph.maxLines, 2);
      expect(paragraph.didExceedMaxLines, isFalse);
      final boxes = paragraph.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: message.length),
      );
      expect(boxes.map((box) => box.top).toSet(), hasLength(2));
      await waitForDismiss(tester);
    });
  });

  // ============================================================
  // duration 自动消失
  // ============================================================
  group('TToast duration', () {
    testWidgets('短 duration 后 Toast 消失', (tester) async {
      await tester.pumpWidget(wrapWithTheme());

      // 显示 Toast（短 duration）
      final context = tester.element(find.byKey(const Key('toast_host')));
      TToast.showText(
        '短暂提示',
        context: context,
        duration: const Duration(milliseconds: 100),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('短暂提示'), findsOneWidget);

      // 等待 duration + dispose 延迟后消失
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('短暂提示'), findsNothing);
    });

    testWidgets('长 duration Toast 保持显示', (tester) async {
      await tester.pumpWidget(wrapWithTheme());

      final context = tester.element(find.byKey(const Key('toast_host')));
      TToast.showText(
        '长期提示',
        context: context,
        duration: const Duration(seconds: 2),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('长期提示'), findsOneWidget);

      // 短暂等待后仍应显示
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('长期提示'), findsOneWidget);

      // 清理：等待长 duration 过期后消失
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('长期提示'), findsNothing);
    });

    testWidgets('默认 duration 为 2000ms（与 TDesign Mobile 对齐）', (tester) async {
      await tester.pumpWidget(wrapWithTheme());

      final context = tester.element(find.byKey(const Key('toast_host')));
      TToast.showText('默认时长', context: context);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('默认时长'), findsOneWidget);

      // 1500ms 时仍应显示（未到默认 2000ms）
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.text('默认时长'), findsOneWidget);

      // 超过 2000ms + dispose 延迟后消失
      await tester.pump(const Duration(milliseconds: 1000));
      expect(find.text('默认时长'), findsNothing);
    });
  });

  // ============================================================
  // showSuccess / showWarning / showFail
  // ============================================================
  group('TToast 状态图标', () {
    testWidgets('showSuccess 显示成功图标与文案', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showSuccess(
          '成功',
          context: context,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('成功'), findsOneWidget);
      expect(find.byIcon(TIcons.check_circle), findsOneWidget);
      await waitForDismiss(tester);
    });

    testWidgets('showWarning 显示警告图标与文案', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showWarning(
          '警告',
          context: context,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('警告'), findsOneWidget);
      expect(find.byIcon(TIcons.error_circle), findsOneWidget);
      await waitForDismiss(tester);
    });

    testWidgets('showFail 显示失败图标与文案', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showFail(
          '失败',
          context: context,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('失败'), findsOneWidget);
      expect(find.byIcon(TIcons.close_circle), findsOneWidget);
      await waitForDismiss(tester);
    });
  });

  // ============================================================
  // 加载 Toast
  // ============================================================
  group('TToast 加载', () {
    testWidgets('showLoading 显示加载文案', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      final context = tester.element(find.byKey(const Key('toast_host')));
      final id = TToast.showLoading(context: context, text: '加载中');
      // 仅 pump 单帧：TCircleIndicator 有无限旋转动画，pumpAndSettle 会超时
      await tester.pump();
      expect(find.text('加载中'), findsOneWidget);
      TToast.dismissToast(id);
      await tester.pump();
      expect(find.text('加载中'), findsNothing);
    });

    testWidgets('showLoadingWithoutText 仅渲染指示器无文案', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      final context = tester.element(find.byKey(const Key('toast_host')));
      final id = TToast.showLoadingWithoutText(context: context);
      await tester.pump();
      // 不带文案，不应出现加载文案
      expect(find.text('加载中'), findsNothing);
      TToast.dismissToast(id);
      await tester.pump();
    });

    testWidgets('大字号和长文案下 loading 自适应高度且不溢出', (tester) async {
      await tester.pumpWidget(
        wrapWithTheme(textScaler: const TextScaler.linear(2.5)),
      );
      final context = tester.element(find.byKey(const Key('toast_host')));
      final id = TToast.showLoading(context: context, text: '正在加载较长的内容');
      await tester.pump();

      expect(tester.takeException(), isNull);
      final box = toastBoxFinder('正在加载较长的内容').first;
      expect(tester.getSize(box).height, greaterThanOrEqualTo(102));

      TToast.dismissToast(id);
      await tester.pump();
    });

    testWidgets('无文案 loading 在自定义大图标下自适应尺寸', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      final context = tester.element(find.byKey(const Key('toast_host')));
      final id = TToast.showLoadingWithoutText(context: context, iconSize: 64);
      await tester.pump();

      expect(tester.takeException(), isNull);
      final indicator = find.byType(TCircleIndicator);
      final decoratedBox = find.ancestor(
        of: indicator,
        matching: find.byWidgetPredicate(
          (widget) => widget is Container && widget.decoration is BoxDecoration,
        ),
      );
      expect(
        tester.getSize(decoratedBox.first).height,
        greaterThanOrEqualTo(112),
      );

      TToast.dismissToast(id);
      await tester.pump();
    });
  });

  // ============================================================
  // dismiss 关闭
  // ============================================================
  group('TToast dismiss 关闭', () {
    testWidgets('同一 toastId 重复展示会替换旧实例', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      final context = tester.element(find.byKey(const Key('toast_host')));

      TToast.showText(
        '旧 Toast',
        context: context,
        toastId: 'same',
        overlay: const TOverlayConfig(preventScrollThrough: true),
      );
      await tester.pump();
      TToast.showText('新 Toast', context: context, toastId: 'same');
      await tester.pump();

      expect(find.text('旧 Toast'), findsNothing);
      expect(find.text('新 Toast'), findsOneWidget);
      TToast.dismissToast('same');
      await tester.pump();
      expect(find.text('新 Toast'), findsNothing);
    });

    testWidgets('dismissToast 关闭指定 Toast', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      final context = tester.element(find.byKey(const Key('toast_host')));
      final id = TToast.showText(
        '可关闭',
        context: context,
        duration: const Duration(seconds: 10),
      );
      await tester.pump();
      expect(find.text('可关闭'), findsOneWidget);
      TToast.dismissToast(id);
      await tester.pump();
      expect(find.text('可关闭'), findsNothing);
    });

    testWidgets('不同 toastId 的多实例 Toast 并存', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      final context = tester.element(find.byKey(const Key('toast_host')));
      TToast.showText(
        'A',
        context: context,
        toastId: 'a',
        duration: const Duration(seconds: 10),
      );
      TToast.showText(
        'B',
        context: context,
        toastId: 'b',
        duration: const Duration(seconds: 10),
      );
      await tester.pump();
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      TToast.dismissAll();
      await tester.pump();
      expect(find.text('A'), findsNothing);
      expect(find.text('B'), findsNothing);
    });

    testWidgets('按返回 id 关闭加载 Toast 不影响普通 Toast', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      final context = tester.element(find.byKey(const Key('toast_host')));
      TToast.showText(
        '普通',
        context: context,
        toastId: 'text',
        duration: const Duration(seconds: 10),
      );
      final loadingId = TToast.showLoading(
        context: context,
        text: '加载中',
        toastId: 'loading',
      );
      // 仅 pump 单帧，避免 TCircleIndicator 无限动画导致 pumpAndSettle 超时
      await tester.pump();
      expect(find.text('加载中'), findsOneWidget);
      TToast.dismissToast(loadingId);
      await tester.pump();
      expect(find.text('加载中'), findsNothing);
      expect(find.text('普通'), findsOneWidget);
      TToast.dismissAll();
    });

    testWidgets('未指定 toastId 重复展示时后一次替换前一次，不叠加', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      final context = tester.element(find.byKey(const Key('toast_host')));

      // 连续点击两次（不传 toastId），应只显示最新一次，旧的被替换
      TToast.showText('第一次', context: context);
      await tester.pump();
      TToast.showText('第二次', context: context);
      await tester.pump();

      expect(find.text('第一次'), findsNothing);
      expect(find.text('第二次'), findsOneWidget);
      // 只存在一个 toast 容器（无叠加），背景不会因半透明叠加而加深
      expect(
        find.byWidgetPredicate(
          (w) => w is Container && w.decoration is BoxDecoration,
        ),
        findsOneWidget,
      );

      TToast.dismissAll();
      await tester.pump();
      expect(find.text('第二次'), findsNothing);
    });
  });

  // ============================================================
  // preventScrollThrough / customWidget
  // ============================================================
  group('TToast 遮罩与自定义', () {
    testWidgets('TOverlayConfig.preventScrollThrough 渲染全屏遮罩', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showText(
          '防触',
          context: context,
          overlay: const TOverlayConfig(preventScrollThrough: true),
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('防触'), findsOneWidget);
      // preventScrollThrough 时使用全屏拦截层
      expect(find.byType(Positioned), findsWidgets);
      await waitForDismiss(tester);
    });

    testWidgets('showOverlay 渲染可见半透明蒙层', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showText(
          '遮罩',
          context: context,
          overlay: const TOverlayConfig(showOverlay: true, opacity: 0.5),
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('遮罩'), findsOneWidget);
      // showOverlay 时全屏蒙层颜色为半透明黑
      final mask = find.byWidgetPredicate(
        (w) => w is Container && w.color == Colors.black.withValues(alpha: 0.5),
      );
      expect(mask, findsOneWidget);
      await waitForDismiss(tester);
    });

    testWidgets('TOverlayConfig.color 覆盖默认蒙层色', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showText(
          '遮罩色',
          context: context,
          overlay: const TOverlayConfig(showOverlay: true, color: Colors.red),
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('遮罩色'), findsOneWidget);
      final mask = find.byWidgetPredicate(
        (w) => w is Container && w.color == Colors.red,
      );
      expect(mask, findsOneWidget);
      await waitForDismiss(tester);
    });

    testWidgets('TOverlayConfig 同时控制拦截与遮罩', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showText(
          '拦截',
          context: context,
          overlay: const TOverlayConfig(
            showOverlay: true,
            opacity: 0.5,
            preventScrollThrough: true,
          ),
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('拦截'), findsOneWidget);
      // 存在全屏拦截/蒙层
      expect(find.byType(Positioned), findsWidgets);
      await waitForDismiss(tester);
    });

    testWidgets('customWidget 渲染自定义内容', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showText(
          '忽略',
          context: context,
          customWidget: const Text('自定义内容'),
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('自定义内容'), findsOneWidget);
      await waitForDismiss(tester);
    });
  });

  // ============================================================
  // placement 展示位置
  // ============================================================
  group('TToast placement 展示位置', () {
    testWidgets('默认 middle 中心位于 45%', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showText(
          '居中',
          context: context,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('居中'), findsOneWidget);
      // 无蒙层/拦截时按实际中心位置定位
      expectToastCenter(tester, find.text('居中'), 0.45);
      await waitForDismiss(tester);
    });

    testWidgets('placement top 顶部对齐', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showText(
          '顶部',
          context: context,
          placement: TToastPlacement.top,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('顶部'), findsOneWidget);
      expectToastCenter(tester, find.text('顶部'), 0.25);
      await waitForDismiss(tester);
    });

    testWidgets('placement bottom 底部对齐', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showText(
          '底部',
          context: context,
          placement: TToastPlacement.bottom,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('底部'), findsOneWidget);
      expectToastCenter(tester, find.text('底部'), 0.75);
      await waitForDismiss(tester);
    });

    testWidgets('placement 与 overlay 组合：有蒙层时位置仍生效', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showText(
          '顶部遮罩',
          context: context,
          placement: TToastPlacement.top,
          overlay: const TOverlayConfig(showOverlay: true, opacity: 0.5),
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('顶部遮罩'), findsOneWidget);
      // 有蒙层时 Toast 中心仍按 Overlay 高度定位
      expectToastCenter(tester, find.text('顶部遮罩'), 0.25);
      // 可见蒙层仍渲染
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Container && w.color == Colors.black.withValues(alpha: 0.5),
        ),
        findsOneWidget,
      );
      await waitForDismiss(tester);
    });
  });

  // ============================================================
  // 各 showXxx 方法透传 overlay / placement 契约
  // ============================================================
  group('TToast showXxx 透传 overlay / placement', () {
    testWidgets('showIconText 透传 overlay（可见蒙层）', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showIconText(
          '图标遮罩',
          icon: Icons.info,
          context: context,
          overlay: const TOverlayConfig(showOverlay: true, opacity: 0.5),
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('图标遮罩'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Container && w.color == Colors.black.withValues(alpha: 0.5),
        ),
        findsOneWidget,
      );
      await waitForDismiss(tester);
    });

    testWidgets('showIconText 透传 placement', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showIconText(
          '图标底部',
          icon: Icons.info,
          context: context,
          placement: TToastPlacement.bottom,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('图标底部'), findsOneWidget);
      expectToastCenter(tester, find.text('图标底部'), 0.75);
      await waitForDismiss(tester);
    });

    testWidgets('showSuccess 透传 overlay 与 placement', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showSuccess(
          '成功遮罩',
          context: context,
          placement: TToastPlacement.top,
          overlay: const TOverlayConfig(showOverlay: true, opacity: 0.5),
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('成功遮罩'), findsOneWidget);
      expect(find.byIcon(TIcons.check_circle), findsOneWidget);
      expectToastCenter(tester, find.text('成功遮罩'), 0.25);
      await waitForDismiss(tester);
    });

    testWidgets('showWarning 透传 overlay（拦截点击）', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showWarning(
          '警告拦截',
          context: context,
          overlay: const TOverlayConfig(preventScrollThrough: true),
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('警告拦截'), findsOneWidget);
      expect(find.byIcon(TIcons.error_circle), findsOneWidget);
      // preventScrollThrough 时渲染全屏拦截层
      expect(find.byType(Positioned), findsWidgets);
      await waitForDismiss(tester);
    });

    testWidgets('showFail 透传 placement', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showFail(
          '失败底部',
          context: context,
          placement: TToastPlacement.bottom,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('失败底部'), findsOneWidget);
      expect(find.byIcon(TIcons.close_circle), findsOneWidget);
      expectToastCenter(tester, find.text('失败底部'), 0.75);
      await waitForDismiss(tester);
    });

    testWidgets('showLoading 透传 overlay（可见蒙层）', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      final context = tester.element(find.byKey(const Key('toast_host')));
      final id = TToast.showLoading(
        context: context,
        text: '加载遮罩',
        overlay: const TOverlayConfig(showOverlay: true, opacity: 0.5),
      );
      await tester.pump();
      expect(find.text('加载遮罩'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Container && w.color == Colors.black.withValues(alpha: 0.5),
        ),
        findsOneWidget,
      );
      TToast.dismissToast(id);
      await tester.pump();
    });

    testWidgets('showLoadingWithoutText 透传 placement', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      final context = tester.element(find.byKey(const Key('toast_host')));
      final id = TToast.showLoadingWithoutText(
        context: context,
        placement: TToastPlacement.top,
      );
      await tester.pump();
      expectToastCenter(tester, find.byType(TCircleIndicator), 0.25);
      TToast.dismissToast(id);
      await tester.pump();
    });
  });

  // ============================================================
  // TOverlayConfig 默认值契约
  // ============================================================
  group('TToast TOverlayConfig 默认值契约', () {
    testWidgets('默认 opacity 0.2 派生蒙层色', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showText(
          '默认透明度',
          context: context,
          overlay: const TOverlayConfig(showOverlay: true),
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('默认透明度'), findsOneWidget);
      // 未传 opacity 时默认 0.2，蒙层色为黑色@0.2
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Container && w.color == Colors.black.withValues(alpha: 0.2),
        ),
        findsOneWidget,
      );
      await waitForDismiss(tester);
    });

    testWidgets('showOverlay 与 preventScrollThrough 均关闭时不渲染蒙层/拦截层', (
      tester,
    ) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showText(
          '无遮罩',
          context: context,
          overlay: const TOverlayConfig(),
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(find.text('无遮罩'), findsOneWidget);
      // 两者皆关：没有全屏蒙层，中心位置仍保持一致
      expectToastCenter(tester, find.text('无遮罩'), 0.45);
      // 无可见蒙层：不存在黑色蒙层 Container（遮罩色），且无全屏 Positioned 拦截层
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Container && w.color == Colors.black.withValues(alpha: 0.2),
        ),
        findsNothing,
      );
      await waitForDismiss(tester);
    });
  });

  test('TToastThemeData merge copyWith and lerp preserve every field', () {
    const base = TToastThemeData(
      backgroundColor: Colors.black,
      textStyle: TextStyle(fontSize: 12),
      iconSize: 16,
      iconColor: Colors.white,
      borderRadius: 4,
      padding: EdgeInsets.all(8),
      maxWidth: 120,
    );
    const override = TToastThemeData(
      backgroundColor: Colors.red,
      textStyle: TextStyle(fontSize: 16),
      iconSize: 24,
      iconColor: Colors.blue,
      borderRadius: 8,
      padding: EdgeInsets.all(12),
      maxWidth: 240,
    );

    expect(identical(base.merge(null), base), isTrue);
    final merged = base.merge(override);
    expect(merged.backgroundColor, Colors.red);
    expect(merged.textStyle, const TextStyle(fontSize: 16));
    expect(merged.iconSize, 24);
    expect(merged.iconColor, Colors.blue);
    expect(merged.borderRadius, 8);
    expect(merged.padding, const EdgeInsets.all(12));
    expect(merged.maxWidth, 240);

    final copied = base.copyWith(
      backgroundColor: Colors.green,
      textStyle: const TextStyle(fontSize: 14),
      iconSize: 20,
      iconColor: Colors.orange,
      borderRadius: 6,
      padding: const EdgeInsets.all(10),
      maxWidth: 180,
    );
    expect(copied.backgroundColor, Colors.green);
    expect(copied.textStyle, const TextStyle(fontSize: 14));
    expect(copied.iconSize, 20);
    expect(copied.iconColor, Colors.orange);
    expect(copied.borderRadius, 6);
    expect(copied.padding, const EdgeInsets.all(10));
    expect(copied.maxWidth, 180);

    final lerped = base.lerp(override, 0.5);
    expect(lerped.backgroundColor, Color.lerp(Colors.black, Colors.red, 0.5));
    expect(
      lerped.textStyle,
      TextStyle.lerp(base.textStyle, override.textStyle, 0.5),
    );
    expect(lerped.iconSize, 20);
    expect(lerped.iconColor, Color.lerp(Colors.white, Colors.blue, 0.5));
    expect(lerped.borderRadius, 6);
    expect(lerped.padding, const EdgeInsets.all(10));
    expect(lerped.maxWidth, 180);
    expect(identical(base.lerp(null, 0.5), base), isTrue);
    expect(TToastThemeData.lerpDouble(null, null, 0.5), isNull);
  });

  group('TToast maxWidth 实例参数', () {
    BoxConstraints toastConstraints(WidgetTester tester, String text) {
      return tester
          .widget<ConstrainedBox>(
            find.ancestor(
              of: find.text(text),
              matching: find.byType(ConstrainedBox),
            ),
          )
          .constraints;
    }

    testWidgets('showText 的 maxWidth 覆盖默认宽度', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      await showToastAndPump(tester, (context) {
        TToast.showText(
          '实例宽度',
          context: context,
          maxWidth: 230,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(toastConstraints(tester, '实例宽度').maxWidth, 230);
      await waitForDismiss(tester);
    });

    testWidgets('主题 maxWidth 与实例 maxWidth 同时配置时以实例为准', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: fullTheme(toastTheme: const TToastThemeData(maxWidth: 240)),
          home: Scaffold(
            body: Builder(
              key: const Key('toast_host'),
              builder: (_) => const SizedBox(),
            ),
          ),
        ),
      );
      await showToastAndPump(tester, (context) {
        TToast.showText(
          '覆盖主题',
          context: context,
          maxWidth: 200,
          duration: const Duration(milliseconds: 100),
        );
      });
      expect(toastConstraints(tester, '覆盖主题').maxWidth, 200);
      await waitForDismiss(tester);
    });

    testWidgets('showFail 支持 maxWidth 直接加宽', (tester) async {
      await tester.pumpWidget(wrapWithTheme());
      const message = '提交失败，请检查网络连接后重试';
      await showToastAndPump(tester, (context) {
        TToast.showFail(
          message,
          context: context,
          maxLines: 2,
          maxWidth: 280,
          duration: const Duration(milliseconds: 100),
        );
      });
      final width = tester.getSize(toastBoxFinder(message)).width;
      expect(width, greaterThan(185));
      expect(width, lessThanOrEqualTo(280));
      await waitForDismiss(tester);
    });
  });
}

class _ToastContentLifecycleProbe extends StatefulWidget {
  const _ToastContentLifecycleProbe({
    required this.onMount,
    required this.onDispose,
  });
  final VoidCallback onMount;
  final VoidCallback onDispose;
  @override
  State<_ToastContentLifecycleProbe> createState() =>
      _ToastContentLifecycleProbeState();
}

class _ToastContentLifecycleProbeState
    extends State<_ToastContentLifecycleProbe> {
  @override
  void initState() {
    super.initState();
    widget.onMount();
  }

  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const Text('content lifecycle');
}
