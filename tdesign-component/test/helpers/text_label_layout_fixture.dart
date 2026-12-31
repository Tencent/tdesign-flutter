import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import 'component_golden_fonts.dart';

// Deterministic fonts and host shared by component label-layout regressions.
Future<void> loadLabelLayoutFonts() async {
  await loadComponentGoldenFonts();
  await (FontLoader('TDesignAvatarLabelCJK')..addFont(
        File(
          'example/test/fonts/AvatarLabelCJK-Regular.otf',
        ).readAsBytes().then(ByteData.sublistView),
      ))
      .load();
}

ThemeData labelLayoutTheme() {
  final base = componentGoldenTheme(Brightness.light);
  final token = base.extension<TThemeData>()!;
  return base.mergeExtension(
    token.copyWith(
      fontFamilyMap: {
        'fontFamily': FontFamily(
          fontFamily: 'Roboto',
          fallback: [
            'TDesignAvatarLabelCJK',
            'TDesignGoldenCJK',
            'TDesignAlignmentCJK',
          ],
        ),
      },
    ),
  );
}

Widget labelLayoutApp(Widget child, double scale, {bool bold = false}) =>
    MaterialApp(
      theme: labelLayoutTheme(),
      home: MediaQuery(
        data: MediaQueryData(
          textScaler: TextScaler.linear(scale),
          boldText: bold,
        ),
        child: Scaffold(body: Center(child: child)),
      ),
    );

RenderParagraph labelLayoutParagraph(WidgetTester tester, Finder within) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: within, matching: find.byType(RichText)).last,
    );

class LabelLayoutNonlinearScaler extends TextScaler {
  const LabelLayoutNonlinearScaler();
  @override
  double scale(double fontSize) => fontSize * (1 + fontSize / 10);
  @override
  double get textScaleFactor => scale(14) / 14;
}
