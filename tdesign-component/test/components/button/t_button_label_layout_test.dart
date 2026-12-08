import 'package:flutter_test/flutter_test.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../helpers/text_label_layout_fixture.dart';

void main() {
  setUpAll(loadLabelLayoutFonts);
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
