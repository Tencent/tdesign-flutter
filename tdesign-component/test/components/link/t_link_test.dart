import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../support/token_consumption_evidence.dart';

void main() {
  linkTokenConsumptionTests();
  Widget wrap(Widget child, {TLinkThemeData? linkTheme}) {
    final token = TThemeData.defaultData();
    var theme = TThemeBuilder.light(token);
    if (linkTheme != null) {
      theme = theme.mergeExtension(linkTheme);
    }
    return MaterialApp(
      theme: theme,
      home: Scaffold(body: Center(child: child)),
    );
  }

  TextStyle linkStyle(WidgetTester tester, String text) {
    return DefaultTextStyle.of(tester.element(find.text(text))).style;
  }

  testWidgets('默认为 medium / default 且不自动生成图标', (tester) async {
    final token = TThemeData.defaultData();
    await tester.pumpWidget(
      wrap(const TLink(onPressed: _noop, child: Text('跳转链接'))),
    );

    final style = linkStyle(tester, '跳转链接');
    expect(style.fontSize, 14);
    expect(style.height, 22 / 14);
    expect(style.color, token.textColorPrimary);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('下划线、前置图标和后置图标可同时组合', (tester) async {
    await tester.pumpWidget(
      wrap(
        const TLink(
          prefixIcon: Icon(Icons.link),
          suffixIcon: Icon(Icons.open_in_new),
          underline: true,
          onPressed: _noop,
          child: Text('组合链接'),
        ),
      ),
    );

    expect(find.byIcon(Icons.link), findsOneWidget);
    expect(find.byIcon(Icons.open_in_new), findsOneWidget);
    final decoration = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((widget) => widget.decoration)
        .whereType<BoxDecoration>()
        .where((value) => value.border != null);
    expect(decoration, isNotEmpty);
  });

  testWidgets('只渲染显式传入的单侧图标', (tester) async {
    await tester.pumpWidget(
      wrap(
        const Column(
          children: [
            TLink(
              prefixIcon: Icon(Icons.arrow_back),
              onPressed: _noop,
              child: Text('前置'),
            ),
            TLink(
              suffixIcon: Icon(Icons.arrow_forward),
              onPressed: _noop,
              child: Text('后置'),
            ),
          ],
        ),
      ),
    );

    expect(find.byType(Icon), findsNWidgets(2));
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
  });

  testWidgets('图标尺寸与图文间距符合默认配置', (tester) async {
    await tester.pumpWidget(
      wrap(
        const TLink(
          prefixIcon: Icon(Icons.link),
          suffixIcon: Icon(Icons.open_in_new),
          size: TLinkSize.small,
          onPressed: _noop,
          child: Text('图标链接'),
        ),
      ),
    );

    final iconTheme = IconTheme.of(tester.element(find.byIcon(Icons.link)));
    expect(iconTheme.size, 14);
    final gaps = tester
        .widgetList<SizedBox>(find.byType(SizedBox))
        .where((widget) => widget.width == 4);
    expect(gaps.length, 2);
  });

  testWidgets('没有内容时图标之间不生成图文间距', (tester) async {
    await tester.pumpWidget(
      wrap(
        const TLink(
          prefixIcon: Icon(Icons.link),
          suffixIcon: Icon(Icons.open_in_new),
          onPressed: _noop,
        ),
      ),
    );

    final gaps = tester
        .widgetList<SizedBox>(
          find.descendant(
            of: find.byType(TLink),
            matching: find.byType(SizedBox),
          ),
        )
        .where((widget) => widget.width == 4);
    expect(gaps, isEmpty);
  });

  testWidgets('点击回调与禁用契约一致', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        Column(
          children: [
            TLink(child: const Text('可点击'), onPressed: () => taps += 1),
            const TLink(onPressed: null, child: Text('禁用')),
          ],
        ),
      ),
    );

    await tester.tap(find.text('可点击'));
    await tester.tap(find.text('禁用'), warnIfMissed: false);
    expect(taps, 1);
    expect(
      linkStyle(tester, '禁用').color,
      TThemeData.defaultData().textColorDisabled,
    );
  });

  testWidgets('悬浮/焦点/按下使用 active Token 反馈', (tester) async {
    final token = TThemeData.defaultData();
    await tester.pumpWidget(
      wrap(
        const TLink(
          colorPreset: TLinkColorPreset.primary,
          onPressed: _noop,
          child: Text('交互链接'),
        ),
      ),
    );

    final link = find.byType(InkWell);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(link));
    await tester.pump();
    expect(linkStyle(tester, '交互链接').color, token.brandColorActive);

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(linkStyle(tester, '交互链接').color, token.brandColor);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(linkStyle(tester, '交互链接').color, token.brandColorActive);

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(linkStyle(tester, '交互链接').color, token.brandColor);

    final touch = await tester.startGesture(tester.getCenter(link));
    await tester.pump();
    expect(linkStyle(tester, '交互链接').color, token.brandColorActive);

    await touch.up();
    await tester.pump();
    expect(linkStyle(tester, '交互链接').color, token.brandColor);

    await mouse.removePointer();
  });

  testWidgets('实例选择器与 Theme 视觉字段独立生效', (tester) async {
    await tester.pumpWidget(
      wrap(
        const TLink(
          size: TLinkSize.small,
          colorPreset: TLinkColorPreset.danger,
          underline: false,
          onPressed: _noop,
          child: Text('优先级'),
        ),
        linkTheme: const TLinkThemeData(
          textStyle: TextStyle(fontWeight: FontWeight.w700),
          iconGap: 12,
        ),
      ),
    );

    final style = linkStyle(tester, '优先级');
    expect(style.fontSize, 12);
    expect(style.fontWeight, FontWeight.w700);
    expect(style.color, TThemeData.defaultData().errorColor);
  });

  testWidgets('保留 child 显式 TextStyle 的 Flutter 原生覆盖语义', (tester) async {
    await tester.pumpWidget(
      wrap(
        const TLink(
          onPressed: _noop,
          child: Text('自定义', style: TextStyle(color: Colors.purple)),
        ),
      ),
    );

    expect(tester.widget<Text>(find.text('自定义')).style?.color, Colors.purple);
  });

  testWidgets('提供 link 语义和 tooltip', (tester) async {
    await tester.pumpWidget(
      wrap(
        const TLink(
          semanticLabel: '打开官网',
          tooltip: '查看官网',
          onPressed: _noop,
          child: Text('官网'),
        ),
      ),
    );

    expect(find.byType(Tooltip), findsOneWidget);
    final semanticsFinder = find.descendant(
      of: find.byType(TLink),
      matching: find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.link == true,
      ),
    );
    expect(semanticsFinder, findsOneWidget);
    final semantics = tester.widget<Semantics>(semanticsFinder);
    expect(semantics.properties.label, '打开官网');
    expect(semantics.properties.link, isTrue);
  });
}

void _noop() {}

void linkTokenConsumptionTests() {
  for (final brightness in Brightness.values) {
    for (final custom in [false, true]) {
      testWidgets('token consumption link ${brightness.name} custom=$custom', (
        tester,
      ) async {
        final token = evidenceTokens(brightness, custom: custom);
        for (final entry in [
          (
            TLinkColorPreset.defaultTheme,
            'Default',
            token.textColorPrimary,
            token.brandColorActive,
            token.textColorDisabled,
          ),
          (
            TLinkColorPreset.primary,
            'Primary',
            token.brandColor,
            token.brandColorActive,
            token.brandColorDisabled,
          ),
          (
            TLinkColorPreset.danger,
            'Danger',
            token.errorColor,
            token.errorColorActive,
            token.errorColorDisabled,
          ),
          (
            TLinkColorPreset.warning,
            'Warning',
            token.warningColor,
            token.warningColorActive,
            token.warningColorDisabled,
          ),
          (
            TLinkColorPreset.success,
            'Success',
            token.successColor,
            token.successColorActive,
            token.successColorDisabled,
          ),
        ]) {
          for (final state in ['idle', 'pressed', 'disabled']) {
            await tester.pumpWidget(
              evidenceHost(
                TLink(
                  key: ValueKey('$entry-$state'),
                  colorPreset: entry.$1,
                  onPressed: state == 'disabled' ? null : _noop,
                  prefixIcon: const Icon(Icons.link),
                  child: const Text('token link'),
                ),
                brightness: brightness,
                token: token,
              ),
            );
            await tester.pumpAndSettle();
            final gesture = state == 'pressed'
                ? await tester.startGesture(
                    tester.getCenter(find.byType(TLink)),
                  )
                : null;
            await tester.pump(const Duration(milliseconds: 300));
            final expected = state == 'idle'
                ? entry.$3
                : state == 'pressed'
                ? entry.$4
                : entry.$5;
            final name =
                'link${entry.$2}${state == 'idle'
                    ? 'Color'
                    : state == 'pressed'
                    ? 'ActiveColor'
                    : 'DisabledColor'}';
            final scenario = '${brightness.name}/custom=$custom/$state';
            tokenObservation(
              name,
              scenario: '$scenario/text',
              actual: DefaultTextStyle.of(
                tester.element(find.text('token link')),
              ).style.color,
              expected: expected,
            );
            tokenObservation(
              name,
              scenario: '$scenario/icon',
              actual: IconTheme.of(
                tester.element(find.byIcon(Icons.link)),
              ).color,
              expected: expected,
            );
            await gesture?.up();
            await tester.pumpAndSettle();
          }
        }
        await tester.pumpWidget(
          evidenceHost(
            const TLink(onPressed: _noop, child: Text('theme link')),
            brightness: brightness,
            token: token,
            extensions: const [
              TLinkThemeData(textStyle: TextStyle(color: Colors.lime)),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(
          DefaultTextStyle.of(
            tester.element(find.text('theme link')),
          ).style.color,
          Colors.lime,
        );
      });
    }
  }
}
