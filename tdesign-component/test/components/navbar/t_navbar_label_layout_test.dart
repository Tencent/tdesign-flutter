import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../helpers/component_golden_fonts.dart';
import '../../helpers/text_label_layout_fixture.dart';

void main() {
  setUpAll(loadLabelLayoutFonts);
  for (final scale in [1.0, 2.0, 3.0]) {
    for (final td in [false, true]) {
      for (final bold in [false, true]) {
        testWidgets(
          'navbar follows AppBar title scaling with fixed height $scale TText=$td bold=$bold',
          (tester) async {
            for (final label in [
              '一二三',
              '按钮',
              'A不aa',
              'かな',
              '확인',
              '12',
              'AAAAAAAAAAAAAAAAAAAAAAAA',
            ]) {
              var backs = 0;
              final nav = TNavBar(
                useDefaultBack: true,
                onBack: () => backs++,
                title: td ? TText(label) : Text(label),
              );
              await tester.pumpWidget(
                labelLayoutApp(
                  SizedBox(width: 250, child: nav),
                  scale,
                  bold: bold,
                ),
              );
              await tester.pumpAndSettle();
              final p = labelLayoutParagraph(tester, find.byType(TNavBar));
              final painter = TextPainter(
                text: p.text,
                strutStyle: p.strutStyle,
                textDirection: p.textDirection,
                textScaler: p.textScaler,
                maxLines: p.maxLines,
                ellipsis: '\u2026',
              )..layout(maxWidth: p.size.width);
              expect(nav.preferredSize.height, 48);
              expect(tester.getSize(find.byType(TNavBar)).height, 48);
              expect(
                find.descendant(
                  of: find.byType(TNavBar),
                  matching: find.byType(ClipRect),
                ),
                findsOneWidget,
              );
              expect(p.maxLines, 1);
              expect(p.overflow, TextOverflow.ellipsis);
              expect(
                p.strutStyle?.leadingDistribution,
                TextLeadingDistribution.even,
              );
              expect(
                p.textScaler.scale(18),
                closeTo(18 * math.min(scale, 1.34), .001),
              );
              if (label.length > 10) {
                expect(
                  p.didExceedMaxLines,
                  isTrue,
                  reason: '$label $scale TText=$td',
                );
              }
              painter.dispose();
              await tester.tap(find.byIcon(TIcons.chevron_left));
              expect(backs, 1);
              expect(tester.takeException(), isNull);
            }
          },
        );
      }
    }
  }

  for (final td in [false, true]) {
    testWidgets('existing height and title cap preserve safe area TText=$td', (
      tester,
    ) async {
      for (final scale in [1.0, 2.0, 3.0]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: componentGoldenTheme(Brightness.light),
            home: MediaQuery(
              data: MediaQueryData(
                textScaler: TextScaler.linear(scale),
                padding: const EdgeInsets.only(top: 24),
              ),
              child: Builder(
                builder: (context) => Scaffold(
                  appBar: TNavBar(
                    height: 96,
                    useSafeArea: true,
                    title: td ? const TText('按钮') : const Text('按钮'),
                  ),
                  body: const SizedBox.expand(key: ValueKey('body')),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final nav = tester.widget<TNavBar>(find.byType(TNavBar));
        final rect = tester.getRect(find.byType(TNavBar));
        final body = tester.getRect(find.byKey(const ValueKey('body')));
        final p = labelLayoutParagraph(tester, find.byType(TNavBar));
        expect(
          p.textScaler.scale(18),
          closeTo(18 * math.min(scale, 1.34), .001),
        );
        expect(rect.height, closeTo(nav.preferredSize.height + 24, .001));
        expect(body.top, closeTo(rect.bottom, .001));
        expect(rect.height, greaterThanOrEqualTo(p.size.height + 8 + 24));
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets(
    'const navbar keeps its context-free preferred size in Scaffold',
    (tester) async {
      const nav = TNavBar(useSafeArea: true, title: Text('按钮'));
      for (final scale in [1.0, 2.0, 3.0]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: componentGoldenTheme(Brightness.light),
            home: MediaQuery(
              data: MediaQueryData(
                textScaler: TextScaler.linear(scale),
                padding: const EdgeInsets.only(top: 24),
              ),
              child: const Scaffold(
                appBar: nav,
                body: SizedBox.expand(key: ValueKey('body')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final rect = tester.getRect(find.byType(TNavBar));
        expect(nav.height, 48);
        expect(nav.preferredSize.height, 48);
        expect(rect.height, 72);
        expect(
          tester.getRect(find.byKey(const ValueKey('body'))).top,
          rect.bottom,
        );
        final p = labelLayoutParagraph(tester, find.byType(TNavBar));
        expect(
          p.textScaler.scale(18),
          closeTo(18 * math.min(scale, 1.34), .001),
        );
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('navbar title permits explicit scaler and MediaQuery overrides', (
    tester,
  ) async {
    for (final td in [false, true]) {
      for (final explicit in [false, true]) {
        final Widget title;
        if (explicit) {
          title = td
              ? const TText('按钮', textScaler: TextScaler.linear(3))
              : const Text('按钮', textScaler: TextScaler.linear(3));
        } else {
          title = const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(3)),
            child: Text('按钮'),
          );
        }
        await tester.pumpWidget(
          labelLayoutApp(TNavBar(height: 96, title: title), 3),
        );
        final p = labelLayoutParagraph(tester, find.byType(TNavBar));
        expect(p.textScaler.scale(18), 54);
        expect(p.size.height, greaterThanOrEqualTo(78));
        expect(tester.getSize(find.byType(TNavBar)).height, 96);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets(
    'navbar limits only title and preserves body and actions scaling',
    (tester) async {
      await tester.pumpWidget(
        labelLayoutApp(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TNavBar(
                title: Text('Title'),
                actions: [TNavBarItem(customWidget: Text('Action'))],
              ),
              Text('Body'),
            ],
          ),
          3,
        ),
      );
      final title = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text('Title'),
          matching: find.byType(RichText),
        ),
      );
      final action = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text('Action'),
          matching: find.byType(RichText),
        ),
      );
      expect(title.textScaler.scale(18), closeTo(18 * 1.34, .001));
      expect(action.textScaler.scale(18), 54);
      final body = tester.renderObject<RenderParagraph>(
        find.descendant(of: find.text('Body'), matching: find.byType(RichText)),
      );
      expect(body.textScaler.scale(18), 54);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('fixed navbar clips custom action painting before the body', (
    tester,
  ) async {
    final boundary = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: componentGoldenTheme(Brightness.light),
        home: RepaintBoundary(
          key: boundary,
          child: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(3)),
            child: Scaffold(
              primary: false,
              appBar: TNavBar(
                title: const Text('Title'),
                actions: [
                  TNavBarItem(
                    onTap: () {},
                    customWidget: const Text(
                      'HHH',
                      overflow: TextOverflow.visible,
                      style: TextStyle(
                        fontSize: 32,
                        height: 1,
                        color: Color(0xffff0000),
                      ),
                    ),
                  ),
                ],
              ),
              body: const ColoredBox(
                color: Color(0xff00ff00),
                child: SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final render = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundary),
    );
    final pixels = await tester.runAsync(() async {
      final image = await render.toImage();
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      var redPixelsInBody = 0;
      var redPixelsInNav = 0;
      var greenPixelsInBody = 0;
      for (var y = 0; y < math.min(140, image.height); y++) {
        for (var x = 0; x < image.width; x++) {
          final offset = (y * image.width + x) * 4;
          if (bytes.getUint8(offset) > 200 &&
              bytes.getUint8(offset + 1) < 50 &&
              bytes.getUint8(offset + 2) < 50) {
            if (y >= 50) {
              redPixelsInBody++;
            }
            if (y < 48) {
              redPixelsInNav++;
            }
          }
          if (y >= 50 &&
              bytes.getUint8(offset) < 50 &&
              bytes.getUint8(offset + 1) > 200 &&
              bytes.getUint8(offset + 2) < 50) {
            greenPixelsInBody++;
          }
        }
      }
      image.dispose();
      return [redPixelsInBody, redPixelsInNav, greenPixelsInBody];
    });
    expect(pixels![0], 0);
    expect(pixels[1], greaterThan(0));
    expect(pixels[2], greaterThan(0));
    expect(tester.takeException(), isNull);
  });
}
