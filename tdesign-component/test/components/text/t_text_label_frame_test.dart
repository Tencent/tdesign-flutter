import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../helpers/component_golden_fonts.dart';

void main() {
  setUpAll(() async {
    await loadComponentGoldenFonts();
    await (FontLoader('ButtonMultilingualRegression')..addFont(
          File(
            'example/test/fonts/ButtonAlignmentMultilingual-Regular.otf',
          ).readAsBytes().then(ByteData.sublistView),
        ))
        .load();
  });
  Finder paragraphIn(String key) => find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(RichText),
  );
  for (final td in [false, true]) {
    for (final scenario in [
      (1.0, false),
      (2.0, false),
      (3.0, false),
      (3.0, true),
    ]) {
      final scale = scenario.$1;
      final bold = scenario.$2;
      testWidgets(
        'fallback grid preserves native layout ${scale}x TText=$td bold=$bold',
        (tester) async {
          for (final width in <double?>[null, 95]) {
            for (final overflow in [TextOverflow.clip, TextOverflow.ellipsis]) {
              for (final label in ['中A1', 'かなA1かなA1']) {
                var taps = 0;
                Widget text() => td
                    ? TText(
                        label,
                        maxLines: width == null ? 1 : 2,
                        overflow: overflow,
                      )
                    : Text(
                        label,
                        maxLines: width == null ? 1 : 2,
                        overflow: overflow,
                      );
                Widget button(String key, bool original) => SizedBox(
                  width: width,
                  child: TButton(
                    key: ValueKey(key),
                    size: TButtonSize.small,
                    onPressed: () => taps++,
                    child: original ? Builder(builder: (_) => text()) : text(),
                  ),
                );
                final token = TThemeData.defaultData().copyWith(
                  fontFamilyMap: {
                    'fontFamily': FontFamily(
                      fontFamily: 'Roboto',
                      fallback: const ['ButtonMultilingualRegression'],
                    ),
                  },
                );
                await tester.pumpWidget(
                  MaterialApp(
                    theme: TThemeBuilder.light(token),
                    home: MediaQuery(
                      data: MediaQueryData(
                        textScaler: bold
                            ? const _ButtonNonlinearScaler()
                            : TextScaler.linear(scale),
                        boldText: bold,
                      ),
                      child: Scaffold(
                        body: SingleChildScrollView(
                          child: Column(
                            children: [
                              button('fallback-new', false),
                              button('fallback-old', true),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
                await tester.pumpAndSettle();
                final fresh = tester.renderObject<RenderBox>(
                  find.byKey(const ValueKey('fallback-new')),
                );
                final original = tester.renderObject<RenderBox>(
                  find.byKey(const ValueKey('fallback-old')),
                );
                expect(
                  fresh.size,
                  original.size,
                  reason: '$label width=$width overflow=$overflow scale=$scale',
                );
                for (final h in [0.0, double.infinity]) {
                  expect(
                    fresh.getMinIntrinsicWidth(h),
                    closeTo(original.getMinIntrinsicWidth(h), .001),
                  );
                  expect(
                    fresh.getMaxIntrinsicWidth(h),
                    closeTo(original.getMaxIntrinsicWidth(h), .001),
                  );
                }
                for (final w in [70.0, 200.0]) {
                  expect(
                    fresh.getMinIntrinsicHeight(w),
                    closeTo(original.getMinIntrinsicHeight(w), .001),
                  );
                  expect(
                    fresh.getMaxIntrinsicHeight(w),
                    closeTo(original.getMaxIntrinsicHeight(w), .001),
                  );
                }
                final dry = BoxConstraints.loose(const Size(300, 300));
                expect(fresh.getDryLayout(dry), original.getDryLayout(dry));
                final p = tester.renderObject<RenderParagraph>(
                  paragraphIn('fallback-new'),
                );
                expect(p.strutStyle?.forceStrutHeight, isTrue);
                final frame = p.parent! as RenderBox;
                expect(
                  frame.getDryBaseline(
                    frame.constraints,
                    TextBaseline.alphabetic,
                  ),
                  closeTo(
                    p
                        .localToGlobal(
                          Offset(
                            0,
                            p.getDryBaseline(
                              p.constraints,
                              TextBaseline.alphabetic,
                            )!,
                          ),
                          ancestor: frame,
                        )
                        .dy,
                    .001,
                  ),
                );
                await tester.tap(find.byKey(const ValueKey('fallback-new')));
                expect(taps, 1);
                expect(tester.takeException(), isNull);
              }
            }
          }
        },
      );
    }
  }
}

class _ButtonNonlinearScaler extends TextScaler {
  const _ButtonNonlinearScaler();

  @override
  double scale(double fontSize) => fontSize * (1 + fontSize / 7);

  @override
  double get textScaleFactor => scale(14) / 14;
}
