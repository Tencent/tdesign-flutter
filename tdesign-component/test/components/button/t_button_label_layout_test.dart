import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../helpers/text_label_layout_fixture.dart';

void main() {
  setUpAll(loadLabelLayoutFonts);
  for (final gradient in [false, true]) {
    for (final scale in [1.0, 2.0, 3.0]) {
      for (final td in [false, true]) {
        testWidgets(
          'multiline button centers paragraph gradient=$gradient scale=$scale TText=$td',
          (tester) async {
            for (final size in TButtonSize.values) {
              for (final manualBreak in [false, true]) {
                for (final align in [TextAlign.start, TextAlign.center]) {
                  final label = manualBreak
                      ? '按钮 A\n按钮 A 按钮 A'
                      : '按钮 A 按钮 A 按钮 A 按钮 A 按钮 A';
                  final text = td
                      ? TText(label, textAlign: align)
                      : Text(label, textAlign: align);
                  await tester.pumpWidget(
                    labelLayoutApp(
                      Theme(
                        data: gradient
                            ? labelLayoutTheme().mergeExtension(
                                const TButtonThemeData(
                                  gradient: LinearGradient(
                                    colors: [Colors.blue, Colors.red],
                                  ),
                                ),
                              )
                            : labelLayoutTheme(),
                        child: SizedBox(
                          width: 200,
                          child: TButton(
                            size: size,
                            onPressed: () {},
                            child: text,
                          ),
                        ),
                      ),
                      scale,
                    ),
                  );
                  await tester.pumpAndSettle();
                  final p = labelLayoutParagraph(tester, find.byType(TButton));
                  final button = tester.getRect(find.byType(TButton));
                  final paragraph = p.localToGlobal(Offset.zero) & p.size;
                  final painter = TextPainter(
                    text: p.text,
                    textAlign: p.textAlign,
                    textDirection: p.textDirection,
                    textScaler: p.textScaler,
                    strutStyle: p.strutStyle,
                    textHeightBehavior: p.textHeightBehavior,
                    textWidthBasis: p.textWidthBasis,
                    locale: p.locale,
                    maxLines: p.maxLines,
                  )..layout(maxWidth: p.size.width);
                  try {
                    final lines = painter.computeLineMetrics();
                    expect(lines.length, greaterThan(1));
                    expect(p.textAlign, align);
                    expect(p.didExceedMaxLines, isFalse);
                    expect(p.size.height, closeTo(painter.height, 0.01));
                    expect(
                      paragraph.center.dx,
                      closeTo(button.center.dx, 0.01),
                    );
                    expect(
                      paragraph.center.dy,
                      closeTo(button.center.dy, 0.01),
                    );
                    expect(paragraph.top, greaterThanOrEqualTo(button.top));
                    expect(paragraph.bottom, lessThanOrEqualTo(button.bottom));
                    for (final line in lines) {
                      expect(
                        align == TextAlign.center
                            ? line.left + line.width / 2
                            : line.left,
                        closeTo(
                          align == TextAlign.center ? p.size.width / 2 : 0,
                          0.01,
                        ),
                      );
                    }
                  } finally {
                    painter.dispose();
                  }
                  expect(tester.takeException(), isNull);
                }
              }
            }
          },
        );
      }
    }
  }
  for (final scale in [1.0, 2.0, 3.0]) {
    for (final td in [false, true]) {
      testWidgets(
        'button all sizes retain original line height $scale TText=$td',
        (tester) async {
          for (final size in TButtonSize.values) {
            await tester.pumpWidget(
              labelLayoutApp(
                TButton(
                  size: size,
                  onPressed: () {},
                  child: td ? const TText('按钮') : const Text('按钮'),
                ),
                scale,
              ),
            );
            await tester.pumpAndSettle();
            final p = labelLayoutParagraph(tester, find.byType(TButton));
            final base = switch (size) {
              TButtonSize.large => 48.0,
              TButtonSize.medium => 40.0,
              TButtonSize.small => 32.0,
              TButtonSize.extraSmall => 28.0,
            };
            final line = size == TButtonSize.large || size == TButtonSize.medium
                ? 24.0
                : 22.0;
            expect(
              tester.getSize(find.byType(TButton)).height,
              base + (scale - 1) * line,
            );
            expect(p.strutStyle?.forceStrutHeight, isTrue);
          }
        },
      );
    }
  }
}
