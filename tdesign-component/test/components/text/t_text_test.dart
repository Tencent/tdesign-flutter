import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/src/components/text/t_text_styled.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

class _NonlinearTextScaler extends TextScaler {
  const _NonlinearTextScaler();

  @override
  double scale(double fontSize) =>
      fontSize < 20 ? fontSize * 1.8 : fontSize * 1.4;

  @override
  double get textScaleFactor => 1.4;
}

void main() {
  testWidgets(
    'Material typography cannot change TD text; explicit style wins',
    (tester) async {
      for (final m3 in [false, true]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              useMaterial3: m3,
              textTheme: const TextTheme(
                bodyMedium: TextStyle(
                  letterSpacing: 12,
                  wordSpacing: 13,
                  fontFamily: 'external',
                ),
              ),
            ),
            home: const Scaffold(
              body: Column(
                children: [
                  TText('owned'),
                  TText(
                    'explicit',
                    style: TextStyle(
                      letterSpacing: 3,
                      wordSpacing: 4,
                      fontFamily: 'custom',
                    ),
                  ),
                  Text('caller', style: TextStyle(letterSpacing: 7)),
                ],
              ),
            ),
          ),
        );
        final owned = tester
            .renderObject<RenderParagraph>(find.text('owned'))
            .text
            .style!;
        expect(owned.letterSpacing, 0);
        expect(owned.wordSpacing, 0);
        expect(owned.fontFamily, isNot('external'));
        final explicit = tester
            .renderObject<RenderParagraph>(find.text('explicit'))
            .text
            .style!;
        expect(explicit.letterSpacing, 3);
        expect(explicit.wordSpacing, 4);
        expect(explicit.fontFamily, 'custom');
        expect(
          tester
              .renderObject<RenderParagraph>(find.text('caller'))
              .text
              .style!
              .letterSpacing,
          7,
        );
      }
    },
  );

  Widget wrap(Widget child) {
    final theme = TThemeBuilder.light(TThemeData.defaultData());
    return MaterialApp(
      theme: theme,
      home: Scaffold(body: child),
    );
  }

  testWidgets('默认使用 TDesign bodyMedium Token', (tester) async {
    await tester.pumpWidget(wrap(const TText('文本')));
    final text = tester.widget<Text>(find.text('文本'));
    final context = tester.element(find.text('文本'));
    expect(text.style?.fontSize, context.tTheme.fontBodyMedium?.size);
    expect(text.style?.height, context.tTheme.fontBodyMedium?.height);
    expect(text.style?.color, context.tTheme.textColorPrimary);
  });

  testWidgets('组合组件的逐项动态样式不扩展公开 TText 参数', (tester) async {
    final theme = TThemeBuilder.light(TThemeData.defaultData()).mergeExtension(
      const TTextThemeData(textStyle: TextStyle(color: Colors.blue)),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(
          body: TTextStyled(
            '动态',
            style: TextStyle(color: Colors.red, fontSize: 18),
          ),
        ),
      ),
    );

    final rendered = tester.widget<Text>(find.text('动态'));
    expect(rendered.style?.color, Colors.red);
    expect(rendered.style?.fontSize, 18);
  });

  testWidgets('组件 Theme 提供子树默认值，实例便利参数只覆盖当前文字', (tester) async {
    final theme = TThemeBuilder.light(TThemeData.defaultData()).mergeExtension(
      const TTextThemeData(
        textStyle: TextStyle(fontSize: 20, height: 28 / 20, color: Colors.blue),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Column(
            children: [
              const TText('继承'),
              TText(
                '单项',
                font: Font(size: 24, lineHeight: 28),
                style: const TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
      ),
    );
    final inherited = tester.widget<Text>(find.text('继承'));
    final single = tester.widget<Text>(find.text('单项'));
    expect(inherited.style?.fontSize, 20);
    expect(inherited.style?.height, 28 / 20);
    expect(inherited.style?.color, Colors.blue);
    expect(single.style?.fontSize, 24);
    expect(single.style?.color, Colors.red);
    expect(single.style?.height, 28 / 24);
  });

  testWidgets('组件 Theme 的段落默认值仅在实例未指定时生效', (tester) async {
    const themeStrut = StrutStyle(fontSize: 20);
    const instanceStrut = StrutStyle(fontSize: 24);
    const themeHeight = TextHeightBehavior(applyHeightToFirstAscent: false);
    const instanceHeight = TextHeightBehavior(applyHeightToLastDescent: false);
    final theme = TThemeBuilder.light(TThemeData.defaultData()).mergeExtension(
      const TTextThemeData(
        strutStyle: themeStrut,
        textWidthBasis: TextWidthBasis.longestLine,
        textHeightBehavior: themeHeight,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(
          body: Column(
            children: [
              TText('继承段落'),
              TText(
                '覆盖段落',
                strutStyle: instanceStrut,
                textWidthBasis: TextWidthBasis.parent,
                textHeightBehavior: instanceHeight,
              ),
            ],
          ),
        ),
      ),
    );
    final inherited = tester.widget<Text>(find.text('继承段落'));
    final single = tester.widget<Text>(find.text('覆盖段落'));
    expect(inherited.strutStyle, themeStrut);
    expect(inherited.textWidthBasis, TextWidthBasis.longestLine);
    expect(inherited.textHeightBehavior, themeHeight);
    expect(single.strutStyle, instanceStrut);
    expect(single.textWidthBasis, TextWidthBasis.parent);
    expect(single.textHeightBehavior, instanceHeight);
  });

  test('TTextThemeData copyWith 与 lerp 保留段落默认字段', () {
    const base = TTextThemeData(
      textStyle: TextStyle(color: Colors.red),
      strutStyle: StrutStyle(fontSize: 16),
      textWidthBasis: TextWidthBasis.parent,
    );
    const other = TTextThemeData(
      textStyle: TextStyle(color: Colors.blue),
      strutStyle: StrutStyle(fontSize: 20),
      textWidthBasis: TextWidthBasis.longestLine,
    );
    expect(
      base.copyWith(textWidthBasis: TextWidthBasis.longestLine).strutStyle,
      base.strutStyle,
    );
    expect(base.lerp(other, 0.5).textStyle?.color, isNotNull);
    expect(base.lerp(other, 0.25).textWidthBasis, TextWidthBasis.parent);
    expect(base.lerp(other, 0.75).textWidthBasis, TextWidthBasis.longestLine);
  });

  testWidgets('未设置 textScaler 时继承 MediaQuery 非线性缩放器', (tester) async {
    const scaler = _NonlinearTextScaler();
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: scaler),
          child: Scaffold(body: TText('缩放')),
        ),
      ),
    );
    final text = tester.widget<Text>(find.text('缩放'));
    final richText = tester.widget<RichText>(find.byType(RichText).last);
    expect(text.textScaler, isNull);
    expect(richText.textScaler.scale(10), 18);
    expect(richText.textScaler.scale(30), 42);
  });

  testWidgets('显式 textScaler、语义标识和选区颜色透传', (tester) async {
    const scaler = TextScaler.linear(1.2);
    await tester.pumpWidget(
      wrap(
        const TText(
          '原生参数',
          textScaler: scaler,
          semanticsIdentifier: 'text-id',
          selectionColor: Colors.cyan,
        ),
      ),
    );
    final text = tester.widget<Text>(find.text('原生参数'));
    expect(text.textScaler, scaler);
    expect(text.semanticsIdentifier, 'text-id');
    expect(text.selectionColor, Colors.cyan);
  });

  testWidgets('实例 style 和段落字段生效', (tester) async {
    const heightBehavior = TextHeightBehavior(
      applyHeightToFirstAscent: false,
      applyHeightToLastDescent: false,
    );
    const strut = StrutStyle(fontSize: 18, height: 1.3);
    await tester.pumpWidget(
      wrap(
        const TText(
          '主题',
          style: TextStyle(fontSize: 18, height: 26 / 18, color: Colors.orange),
          strutStyle: strut,
          textWidthBasis: TextWidthBasis.longestLine,
          textHeightBehavior: heightBehavior,
        ),
      ),
    );
    final text = tester.widget<Text>(find.text('主题'));
    expect(text.style?.fontSize, 18);
    expect(text.style?.height, 26 / 18);
    expect(text.style?.color, Colors.orange);
    expect(text.strutStyle, strut);
    expect(text.textWidthBasis, TextWidthBasis.longestLine);
    expect(text.textHeightBehavior, heightBehavior);
  });

  testWidgets('组件 Theme 的 Paint 前景色不触发断言', (tester) async {
    final foreground = Paint()..color = Colors.purple;
    final theme = TThemeBuilder.light(TThemeData.defaultData()).mergeExtension(
      TTextThemeData(textStyle: TextStyle(foreground: foreground)),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(body: TText('Paint')),
      ),
    );
    expect(tester.takeException(), isNull);
    final text = tester.widget<Text>(find.text('Paint'));
    expect(text.style?.foreground, foreground);
    expect(text.style?.color, isNull);
  });

  test('裸 TTextSpan 保持空样式', () {
    const span = TTextSpan(
      text: '继承',
      semanticsIdentifier: 'span-id',
      locale: Locale('zh', 'CN'),
      spellOut: false,
    );
    expect(span.style, isNull);
    expect(span.semanticsIdentifier, 'span-id');
    expect(span.locale, const Locale('zh', 'CN'));
    expect(span.spellOut, isFalse);
  });

  test('运行时构建 TTextSpan 保留显式 Span 样式和语义', () {
    final label = String.fromCharCodes([84, 68]);
    const style = TextStyle(color: Colors.red, fontSize: 18);
    final span = TTextSpan(
      text: label,
      style: style,
      semanticsLabel: 'TDesign',
    );
    expect(span.text, label);
    expect(span.style, style);
    expect(span.semanticsLabel, 'TDesign');
  });

  testWidgets('TText.rich 根样式与 TTextSpan 局部样式组合', (tester) async {
    const child = TTextSpan(
      text: '子文本',
      style: TextStyle(color: Colors.red),
    );
    await tester.pumpWidget(
      wrap(
        TText.rich(
          const TextSpan(children: [child]),
          font: Font(size: 24, lineHeight: 32),
          style: const TextStyle(color: Colors.blue),
        ),
      ),
    );
    expect(find.text('子文本'), findsOneWidget);
    expect(child.style?.color, Colors.red);
    expect(child.style?.fontSize, isNull);
  });

  testWidgets('getRawText 复用全部原生参数和样式解析', (tester) async {
    const source = TText(
      '原生 Text',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      semanticsIdentifier: 'raw-id',
      style: TextStyle(color: Colors.teal),
    );
    await tester.pumpWidget(
      wrap(Builder(builder: (context) => source.getRawText(context: context))),
    );
    expect(find.byType(TText), findsNothing);
    final text = tester.widget<Text>(find.text('原生 Text'));
    expect(text.style?.color, Colors.teal);
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
    expect(text.semanticsIdentifier, 'raw-id');
  });

  testWidgets('父 Center 负责行盒垂直居中', (tester) async {
    await tester.pumpWidget(
      wrap(
        const SizedBox(
          key: Key('box'),
          width: 160,
          height: 80,
          child: Center(child: TText('中文 English 😀')),
        ),
      ),
    );
    final boxCenter = tester.getCenter(find.byKey(const Key('box')));
    final textCenter = tester.getCenter(find.text('中文 English 😀'));
    expect(textCenter.dy, closeTo(boxCenter.dy, 0.01));
  });

  testWidgets('不同线性缩放下行盒保持几何居中且不裁切', (tester) async {
    final heights = <double>[];

    for (final scale in const [1.0, 1.5, 2.0]) {
      await tester.pumpWidget(
        wrap(
          SizedBox(
            key: const Key('scaled-box'),
            width: 240,
            height: 96,
            child: Center(
              child: TText(
                '中文 English 😀',
                key: const Key('scaled-text'),
                textScaler: TextScaler.linear(scale),
              ),
            ),
          ),
        ),
      );

      final boxRect = tester.getRect(find.byKey(const Key('scaled-box')));
      final textRect = tester.getRect(find.byKey(const Key('scaled-text')));
      heights.add(textRect.height);

      expect(textRect.center.dy, closeTo(boxRect.center.dy, 0.01));
      expect(textRect.top, greaterThanOrEqualTo(boxRect.top));
      expect(textRect.bottom, lessThanOrEqualTo(boxRect.bottom));
      expect(tester.takeException(), isNull);
    }

    expect(heights[1], greaterThan(heights[0]));
    expect(heights[2], greaterThan(heights[1]));
  });

  testWidgets('中文英文 emoji 多行混排在缩放后不裁切', (tester) async {
    const content = '中文 English 😀\n第二行 Mixed text 🚀';
    await tester.pumpWidget(
      wrap(
        const SizedBox(
          key: Key('multiline-box'),
          width: 240,
          height: 144,
          child: Center(
            child: TText(
              content,
              key: Key('multiline-text'),
              textScaler: TextScaler.linear(2),
            ),
          ),
        ),
      ),
    );

    final boxRect = tester.getRect(find.byKey(const Key('multiline-box')));
    final textRect = tester.getRect(find.byKey(const Key('multiline-text')));
    final paragraph = tester.renderObject<RenderParagraph>(
      find.byKey(const Key('multiline-text')),
    );

    expect(textRect.center.dy, closeTo(boxRect.center.dy, 0.01));
    expect(textRect.top, greaterThanOrEqualTo(boxRect.top));
    expect(textRect.bottom, lessThanOrEqualTo(boxRect.bottom));
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(textRect.height, greaterThan(48));
    expect(tester.takeException(), isNull);
  });

  testWidgets('父 Row.center 负责图标与文字的中心对齐', (tester) async {
    await tester.pumpWidget(
      wrap(
        const SizedBox(
          height: 64,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.info, key: Key('center-icon'), size: 24),
              SizedBox(width: 8),
              TText('中文 English 😀', key: Key('center-text')),
            ],
          ),
        ),
      ),
    );

    final iconCenter = tester.getCenter(find.byKey(const Key('center-icon')));
    final textCenter = tester.getCenter(find.byKey(const Key('center-text')));
    expect(textCenter.dy, closeTo(iconCenter.dy, 0.01));
  });

  testWidgets('TText.rich 使用与普通文本一致的父级居中契约', (tester) async {
    await tester.pumpWidget(
      wrap(
        const SizedBox(
          key: Key('rich-box'),
          width: 200,
          height: 80,
          child: Center(
            child: TText.rich(
              TextSpan(
                children: [
                  TextSpan(text: '中文 '),
                  TextSpan(text: 'English', style: TextStyle(fontSize: 20)),
                  TextSpan(text: ' 😀'),
                ],
              ),
              key: Key('rich-text'),
            ),
          ),
        ),
      ),
    );

    final boxRect = tester.getRect(find.byKey(const Key('rich-box')));
    final textRect = tester.getRect(find.byKey(const Key('rich-text')));
    expect(textRect.center.dy, closeTo(boxRect.center.dy, 0.01));
    expect(textRect.top, greaterThanOrEqualTo(boxRect.top));
    expect(textRect.bottom, lessThanOrEqualTo(boxRect.bottom));
  });

  testWidgets('父级 baseline 布局同时支持 TText 与原生 Text', (tester) async {
    await tester.pumpWidget(
      wrap(
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            TText('中文 😀', font: Font(size: 24, lineHeight: 24)),
            const Text('English', style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
    final tTextRender = tester.renderObject<RenderParagraph>(
      find.text('中文 😀'),
    );
    final nativeRender = tester.renderObject<RenderParagraph>(
      find.text('English'),
    );
    final tTextBaseline =
        tester.getTopLeft(find.text('中文 😀')).dy +
        tTextRender.getDryBaseline(
          BoxConstraints.tight(tTextRender.size),
          TextBaseline.alphabetic,
        )!;
    final nativeBaseline =
        tester.getTopLeft(find.text('English')).dy +
        nativeRender.getDryBaseline(
          BoxConstraints.tight(nativeRender.size),
          TextBaseline.alphabetic,
        )!;
    expect(tTextBaseline, closeTo(nativeBaseline, 0.01));
  });
}
