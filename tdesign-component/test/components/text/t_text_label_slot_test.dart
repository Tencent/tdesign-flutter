import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/src/components/text/t_text_label_slot.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../helpers/text_label_layout_fixture.dart';

void main() {
  setUpAll(loadLabelLayoutFonts);
  testWidgets('plain Text envelope includes system bold metrics', (
    tester,
  ) async {
    const style = TextStyle(
      fontFamily: 'Roboto',
      fontSize: 14,
      height: 22 / 14,
    );
    const text = Text('AA', style: style);
    Size? measured;
    await tester.pumpWidget(
      labelLayoutApp(
        Builder(
          builder: (context) {
            measured = TTextLabelSlot.naturalSize(
              context,
              text,
              defaults: style,
            );
            return const SizedBox();
          },
        ),
        2,
        bold: true,
      ),
    );
    final painter = TextPainter(
      text: TextSpan(
        text: 'AA',
        style: style.copyWith(fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
      textScaler: const TextScaler.linear(2),
    )..layout();
    expect(measured!.width, greaterThanOrEqualTo(painter.width - .001));
    expect(measured!.height, greaterThanOrEqualTo(painter.height - .001));
    painter.dispose();
  });

  testWidgets('native label slot preserves the plain paragraph height', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0, 3.0]) {
      for (final td in [false, true]) {
        final label = td ? const TText('AA') : const Text('AA');
        await tester.pumpWidget(
          labelLayoutApp(
            DefaultTextStyle(
              style: const TextStyle(
                fontFamily: 'Roboto',
                fontSize: 14,
                height: 22 / 14,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TTextLabelSlot(key: const ValueKey('aligned'), child: label),
                  Builder(
                    builder: (_) => td
                        ? const TText('AA', key: ValueKey('original'))
                        : const Text('AA', key: ValueKey('original')),
                  ),
                ],
              ),
            ),
            scale,
          ),
        );
        final aligned = labelLayoutParagraph(
          tester,
          find.byKey(const ValueKey('aligned')),
        );
        final original = labelLayoutParagraph(
          tester,
          find.byKey(const ValueKey('original')),
        );
        expect(aligned.size, original.size);
        expect(
          aligned.strutStyle?.leadingDistribution,
          TextLeadingDistribution.even,
        );
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets(
    'fixed slots retain explicit paragraph metrics and complex content',
    (tester) async {
      const child = Text(
        'Explicit',
        style: TextStyle(fontSize: 11, height: 1.2),
        strutStyle: StrutStyle(fontSize: 11),
      );
      await tester.pumpWidget(labelLayoutApp(const TAvatar(child: child), 3));
      expect(tester.widget<Text>(find.text('Explicit')), same(child));
      const custom = SizedBox(key: ValueKey('custom'), width: 12, height: 13);
      await tester.pumpWidget(labelLayoutApp(const TNavBar(title: custom), 3));
      expect(
        tester.getSize(find.byKey(const ValueKey('custom'))),
        const Size(12, 13),
      );
      await tester.pumpWidget(
        labelLayoutApp(
          const TAvatar(child: TText.rich(TextSpan(text: 'Rich'))),
          3,
        ),
      );
      expect(
        labelLayoutParagraph(tester, find.byType(TAvatar)).strutStyle,
        isNull,
      );
    },
  );

  testWidgets('natural size respects TText font and explicit metrics', (
    tester,
  ) async {
    const defaults = TextStyle(fontSize: 14, height: 1.5);
    for (final font in [null, Font(size: 24, lineHeight: 32)]) {
      final label = TText(
        '按钮A',
        font: font,
        style: const TextStyle(letterSpacing: 2),
      );
      Size? measured;
      await tester.pumpWidget(
        labelLayoutApp(
          Builder(
            builder: (context) {
              measured = TTextLabelSlot.naturalSize(
                context,
                label,
                defaults: defaults,
              );
              return const SizedBox();
            },
          ),
          2,
        ),
      );
      final context = tester.element(find.byType(Builder).last);
      final raw = label.getRawText(context: context);
      final painter = TextPainter(
        text: TextSpan(text: raw.data, style: defaults.merge(raw.style)),
        textDirection: TextDirection.ltr,
        textScaler: const TextScaler.linear(2),
      )..layout();
      expect(measured!.width, greaterThanOrEqualTo(painter.width - .001));
      expect(measured!.height, greaterThanOrEqualTo(painter.height - .001));
      painter.dispose();
    }
  });

  testWidgets('slot leaves explicit font and preserved metrics with caller', (
    tester,
  ) async {
    for (final preserve in [false, true]) {
      final text = TText('按钮', font: Font(size: 24, lineHeight: 32));
      await tester.pumpWidget(
        labelLayoutApp(
          TTextLabelSlot(preserveMetrics: preserve, child: text),
          3,
        ),
      );
      expect(tester.widget<TText>(find.byType(TText)), same(text));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('slot retains identity semantics locale and nonlinear scaling', (
    tester,
  ) async {
    const key = ValueKey('label');
    await tester.pumpWidget(
      labelLayoutApp(
        const SizedBox(
          width: 80,
          height: 20,
          child: TTextLabelSlot(
            singleLine: true,
            child: Text(
              'AA',
              key: key,
              locale: Locale('ja'),
              semanticsLabel: 'Letters',
              textScaler: LabelLayoutNonlinearScaler(),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        1,
      ),
    );
    final text = tester.widget<Text>(find.byKey(key));
    expect(text.locale, const Locale('ja'));
    expect(text.semanticsLabel, 'Letters');
    expect(text.textAlign, TextAlign.center);
    expect(
      text.textScaler!.scale(20) / text.textScaler!.scale(10),
      closeTo(3, .001),
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('plain slot retains native tight-height constraints', (
    tester,
  ) async {
    for (final td in [false, true]) {
      for (final scale in [1.0, 2.0, 3.0]) {
        Widget label() => td ? const TText('AA') : const Text('AA');
        await tester.pumpWidget(
          labelLayoutApp(
            DefaultTextStyle(
              style: const TextStyle(
                fontFamily: 'Roboto',
                fontSize: 14,
                height: 22 / 14,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 80,
                    height: 20,
                    child: TTextLabelSlot(
                      key: const ValueKey('tight-slot'),
                      child: label(),
                    ),
                  ),
                  SizedBox(
                    width: 80,
                    height: 20,
                    child: Builder(
                      key: const ValueKey('tight-native'),
                      builder: (_) => label(),
                    ),
                  ),
                ],
              ),
            ),
            scale,
          ),
        );
        final aligned = labelLayoutParagraph(
          tester,
          find.byKey(const ValueKey('tight-slot')),
        );
        final native = labelLayoutParagraph(
          tester,
          find.byKey(const ValueKey('tight-native')),
        );
        expect(aligned.size, native.size);
        expect(aligned.size.height, 20);
        expect(aligned.textScaler.scale(14), 14 * scale);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('measurement content adds no semantics or selection entry', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      for (final td in [false, true]) {
        final label = td
            ? const TText('中A1', semanticsLabel: 'Accessible label')
            : const Text('中A1', semanticsLabel: 'Accessible label');
        await tester.pumpWidget(
          labelLayoutApp(SelectionArea(child: TTextLabelSlot(child: label)), 3),
        );
        expect(find.bySemanticsLabel('Accessible label'), findsOneWidget);
        final paragraphs = tester.widgetList<RichText>(
          find.byWidgetPredicate((widget) => widget is RichText),
        );
        expect(
          paragraphs.where((paragraph) => paragraph.selectionRegistrar != null),
          hasLength(1),
        );
        expect(tester.takeException(), isNull);
      }
    } finally {
      semantics.dispose();
    }
  });
}
