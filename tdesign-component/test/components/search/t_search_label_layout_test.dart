import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../helpers/text_label_layout_fixture.dart';

void main() {
  setUpAll(loadLabelLayoutFonts);
  for (final scale in [1.0, 2.0, 3.0]) {
    testWidgets('search editor and action share baseline $scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        labelLayoutApp(
          SizedBox(
            width: 350,
            child: TSearchBar(
              initialValue: '按钮',
              actionText: '按钮',
              onActionPressed: () {},
            ),
          ),
          scale,
        ),
      );
      await tester.pumpAndSettle();
      final root = tester.renderObject(find.byType(TSearchBar));
      RenderEditable? editable;
      RenderParagraph? action;
      void visit(RenderObject object) {
        if (object is RenderEditable) {
          editable = object;
        }
        if (object is RenderParagraph && object.text.toPlainText() == '按钮') {
          action = object;
        }
        object.visitChildren(visit);
      }

      visit(root);
      final editor = editable!;
      final label = action!;
      double baseline(RenderBox box) => box
          .localToGlobal(
            Offset(
              0,
              box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!,
            ),
          )
          .dy;
      expect(baseline(label), closeTo(baseline(editor), .001));
      expect(label.strutStyle?.forceStrutHeight, isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}
