import 'package:flutter_test/flutter_test.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

/// 填充按钮的标签色固定取 textColorAnti（白）时，浅色品牌色上的对比度不足：
/// 主题生成器黄色预设 #f3b814 上白字只有 1.80:1，暗色预设 #d8a100 上 2.33:1。
/// 这里断言填充色按对比度选择标签色：反色文字达到 3:1 时保持反色，
/// 否则改用深色文字；默认亮/暗主题与 danger 预设保持原样。
void main() {
  double contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final lighter = la > lb ? la : lb;
    final darker = la > lb ? lb : la;
    return (lighter + 0.05) / (darker + 0.05);
  }

  Widget wrap(
    TThemeData theme,
    Widget child, {
    Brightness brightness = Brightness.light,
  }) {
    return MaterialApp(
      theme: ThemeData(brightness: brightness, extensions: [theme]),
      home: Scaffold(body: child),
    );
  }

  Color labelColorOf(WidgetTester tester) {
    final text = tester.widget<Text>(find.text('Button'));
    final style =
        text.style ??
        DefaultTextStyle.of(tester.element(find.text('Button'))).style;
    return style.color!;
  }

  Widget fillButton(TButtonColorPreset preset) => TButton(
    variant: TButtonVariant.fill,
    colorPreset: preset,
    onPressed: () {},
    child: const Text('Button'),
  );

  testWidgets('默认亮色主题主按钮标签保持反色文字', (tester) async {
    await tester.pumpWidget(
      wrap(TThemeData.defaultData(), fillButton(TButtonColorPreset.primary)),
    );
    expect(labelColorOf(tester), const Color(0xFFFFFFFF));
  });

  testWidgets('默认暗色主题主按钮标签保持反色文字', (tester) async {
    final dark = TThemeData.defaultData().dark!;
    await tester.pumpWidget(
      wrap(
        dark,
        fillButton(TButtonColorPreset.primary),
        brightness: Brightness.dark,
      ),
    );
    expect(labelColorOf(tester), dark.textColorAnti);
  });

  testWidgets('浅色黄色品牌主按钮改用深色文字且对比度达标', (tester) async {
    const brand = Color(0xFFF3B814);
    final theme = TThemeData.defaultData().copyWith(
      colorMap: {'brandColor': brand},
    );
    await tester.pumpWidget(
      wrap(theme, fillButton(TButtonColorPreset.primary)),
    );
    final color = labelColorOf(tester);
    expect(color, isNot(const Color(0xFFFFFFFF)));
    expect(contrast(color, brand), greaterThanOrEqualTo(4.5));
  });

  testWidgets('暗色黄色品牌主按钮改用深色文字且对比度达标', (tester) async {
    const brand = Color(0xFFD8A100);
    final dark = TThemeData.defaultData().dark!.copyWith(
      colorMap: {'brandColor': brand},
    );
    await tester.pumpWidget(
      wrap(
        dark,
        fillButton(TButtonColorPreset.primary),
        brightness: Brightness.dark,
      ),
    );
    final color = labelColorOf(tester);
    expect(color, isNot(const Color(0xFFFFFFFF)));
    expect(contrast(color, brand), greaterThanOrEqualTo(4.5));
  });

  testWidgets('浅色品牌配深色反色文字时保持 Token 配置', (tester) async {
    const brand = Color(0xFF56C08D);
    const anti = Color(0xFF102B1B);
    final dark = TThemeData.defaultData().dark!.copyWith(
      colorMap: {'brandColor': brand, 'textColorAnti': anti},
    );
    await tester.pumpWidget(
      wrap(
        dark,
        fillButton(TButtonColorPreset.primary),
        brightness: Brightness.dark,
      ),
    );
    expect(labelColorOf(tester), anti);
  });

  testWidgets('默认 danger 预设标签保持反色文字', (tester) async {
    await tester.pumpWidget(
      wrap(TThemeData.defaultData(), fillButton(TButtonColorPreset.danger)),
    );
    expect(labelColorOf(tester), const Color(0xFFFFFFFF));
  });

  testWidgets('TThemeBuilder 的 onPrimary 与品牌填充一致', (tester) async {
    final defaultLight = TThemeBuilder.light(TThemeData.defaultData());
    expect(defaultLight.colorScheme.onPrimary, const Color(0xFFFFFFFF));

    const brand = Color(0xFFF3B814);
    final yellow = TThemeData.defaultData().copyWith(
      colorMap: {'brandColor': brand},
    );
    final yellowLight = TThemeBuilder.light(yellow);
    expect(
      contrast(yellowLight.colorScheme.onPrimary, brand),
      greaterThanOrEqualTo(4.5),
    );
    expect(yellowLight.colorScheme.onPrimary, yellow.textColorOnBrand);
  });

  test('textColorOnBrand 支持 theme token 显式覆盖', () {
    const override = Color(0xFF00FF00);
    final theme = TThemeData.defaultData().copyWith(
      colorMap: {'textColorOnBrand': override},
    );
    expect(theme.textColorOnBrand, override);
  });
}
