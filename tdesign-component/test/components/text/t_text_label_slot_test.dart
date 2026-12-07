import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tdesign_flutter/src/components/text/t_text_label_slot.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../helpers/component_golden_fonts.dart';

void main() {
  setUpAll(() async {
    await loadComponentGoldenFonts();
    await (FontLoader('TDesignAvatarLabelCJK')..addFont(
          File(
            'example/test/fonts/AvatarLabelCJK-Regular.otf',
          ).readAsBytes().then(ByteData.sublistView),
        ))
        .load();
  });

  ThemeData testTheme() {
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

  Widget app(Widget child, double scale, {bool bold = false}) => MaterialApp(
    theme: testTheme(),
    home: MediaQuery(
      data: MediaQueryData(
        textScaler: TextScaler.linear(scale),
        boldText: bold,
      ),
      child: Scaffold(body: Center(child: child)),
    ),
  );

  RenderParagraph paragraph(WidgetTester tester, Finder within) =>
      tester.renderObject<RenderParagraph>(
        find.descendant(of: within, matching: find.byType(RichText)).last,
      );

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
                app(SizedBox(width: 250, child: nav), scale, bold: bold),
              );
              await tester.pumpAndSettle();
              final p = paragraph(tester, find.byType(TNavBar));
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

        testWidgets(
          'avatar keeps fixed shape and bounds default letters $scale TText=$td bold=$bold',
          (tester) async {
            for (final shape in TAvatarShape.values) {
              for (final size in TAvatarSize.values) {
                for (final label in [
                  '中',
                  '按钮',
                  'AA',
                  '一二三',
                  'A不aa',
                  'かな',
                  '확인',
                  '12',
                ]) {
                  var taps = 0;
                  await tester.pumpWidget(
                    app(
                      TAvatar(
                        size: size,
                        shape: shape,
                        onTap: () => taps++,
                        child: td ? TText(label) : Text(label),
                      ),
                      scale,
                      bold: bold,
                    ),
                  );
                  await tester.pumpAndSettle();
                  final avatar = find.byType(TAvatar);
                  final dimension = switch (size) {
                    TAvatarSize.small => 40.0,
                    TAvatarSize.medium => 48.0,
                    TAvatarSize.large => 64.0,
                  };
                  final actual = tester.getSize(avatar);
                  expect(actual.width, dimension);
                  expect(actual.width, actual.height);
                  final marker = find.descendant(
                    of: avatar,
                    matching: find.byIcon(TIcons.ellipsis),
                  );
                  if (marker.evaluate().isNotEmpty) {
                    final icon = tester.renderObject<RenderBox>(marker);
                    final rect = MatrixUtils.transformRect(
                      icon.getTransformTo(tester.renderObject(avatar)),
                      Offset.zero & icon.size,
                    );
                    expect(rect.center.dx, closeTo(dimension / 2, .001));
                    expect(rect.center.dy, closeTo(dimension / 2, .001));
                    expect(rect.width, lessThanOrEqualTo(dimension));
                    expect(rect.height, lessThanOrEqualTo(dimension));
                    await tester.tap(avatar);
                    expect(taps, 1);
                    expect(tester.takeException(), isNull);
                    continue;
                  }
                  final p = paragraph(tester, avatar);
                  expect(
                    p.textScaler.scale(p.text.style!.fontSize!),
                    closeTo(p.text.style!.fontSize! * scale, .001),
                  );
                  final painter = TextPainter(
                    text: p.text,
                    strutStyle: p.strutStyle,
                    textDirection: p.textDirection,
                    textScaler: p.textScaler,
                    maxLines: 1,
                    ellipsis: '…',
                  )..layout(maxWidth: p.size.width);
                  final painted = MatrixUtils.transformRect(
                    p.getTransformTo(tester.renderObject(avatar)),
                    Offset.zero & p.size,
                  );
                  final outer = RRect.fromRectAndRadius(
                    Offset.zero & actual,
                    Radius.circular(
                      shape == TAvatarShape.circle ? dimension / 2 : 6,
                    ),
                  ).inflate(.01);
                  for (final point in [
                    painted.topLeft,
                    painted.topRight,
                    painted.bottomLeft,
                    painted.bottomRight,
                  ]) {
                    expect(
                      outer.contains(point),
                      isTrue,
                      reason:
                          '$label $scale $shape must fit rounded boundary: $painted',
                    );
                  }
                  expect(p.maxLines, 1);
                  expect(p.overflow, TextOverflow.ellipsis);
                  painter.dispose();
                  await tester.tap(avatar);
                  expect(taps, 1);
                  expect(tester.takeException(), isNull);
                }
              }
            }
          },
        );
      }

      testWidgets(
        'button all sizes retain original line height $scale TText=$td',
        (tester) async {
          for (final size in TButtonSize.values) {
            await tester.pumpWidget(
              app(
                TButton(
                  size: size,
                  onPressed: () {},
                  child: td ? const TText('按钮') : const Text('按钮'),
                ),
                scale,
              ),
            );
            await tester.pumpAndSettle();
            final p = paragraph(tester, find.byType(TButton));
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

    testWidgets('search editor and action share baseline $scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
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

  for (final scale in [1.0, 2.0, 3.0]) {
    testWidgets('list and bounded group use fixed avatar dimensions $scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 220,
            child: ListView(
              shrinkWrap: true,
              children: const [
                TCell(
                  title: Text('用户'),
                  image: TAvatar(child: Text('按钮')),
                ),
                TAvatarGroup(
                  children: [
                    TAvatar(child: Text('按钮')),
                    TAvatar(child: TText('かな')),
                    TAvatar(child: Text('확인')),
                    TAvatar(child: Text('A不aa')),
                  ],
                ),
              ],
            ),
          ),
          scale,
        ),
      );
      await tester.pumpAndSettle();
      final avatars = find.byType(TAvatar);
      final first = tester.getRect(avatars.first);
      final cell = tester.getRect(find.byType(TCell));
      expect(first.top, greaterThanOrEqualTo(cell.top));
      expect(first.bottom, lessThanOrEqualTo(cell.bottom));
      final group = tester.getRect(find.byType(TAvatarGroup));
      final groupAvatars = find.descendant(
        of: find.byType(TAvatarGroup),
        matching: avatars,
      );
      for (var i = 0; i < groupAvatars.evaluate().length; i++) {
        final r = tester.getRect(groupAvatars.at(i));
        expect(r.top, greaterThanOrEqualTo(group.top));
        expect(r.bottom, lessThanOrEqualTo(group.bottom));
      }
      final scroll = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(TAvatarGroup),
          matching: find.byType(Scrollable),
        ),
      );
      expect(scroll.position.maxScrollExtent, greaterThanOrEqualTo(0));
      if (scroll.position.maxScrollExtent > 0) {
        await tester.drag(find.byType(TAvatarGroup), const Offset(-500, 0));
        await tester.pumpAndSettle();
        expect(scroll.position.pixels, greaterThan(0));
      }
      expect(tester.takeException(), isNull);
    });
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
        final p = paragraph(tester, find.byType(TNavBar));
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
        final p = paragraph(tester, find.byType(TNavBar));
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
        await tester.pumpWidget(app(TNavBar(height: 96, title: title), 3));
        final p = paragraph(tester, find.byType(TNavBar));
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
        app(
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

  testWidgets('avatar explicit typography fits without replacing scaler', (
    tester,
  ) async {
    for (final child in const <Widget>[
      Text(
        'A不aa',
        style: TextStyle(fontSize: 20, height: 1.4),
        textScaler: _NonlinearScaler(),
      ),
      TText(
        'A不aa',
        style: TextStyle(fontSize: 20, height: 1.4),
        textScaler: _NonlinearScaler(),
      ),
    ]) {
      await tester.pumpWidget(app(TAvatar(child: child), 3));
      final marker = find.byIcon(TIcons.ellipsis);
      if (marker.evaluate().isNotEmpty) {
        expect(tester.widget<Icon>(marker).size, 60);
        expect(tester.getSize(find.byType(TAvatar)), const Size.square(48));
        continue;
      }
      final p = paragraph(tester, find.byType(TAvatar));
      expect(p.textScaler, isA<_NonlinearScaler>());
      expect(p.textScaler.scale(20), 60);
      expect(tester.getSize(find.byType(TAvatar)), const Size.square(48));
      final fitted = tester.renderObject<RenderFittedBox>(
        find.descendant(
          of: find.byType(TAvatar),
          matching: find.byType(FittedBox),
        ),
      );
      expect(fitted.size.height, lessThan(fitted.child!.size.height));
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
      await tester.pumpWidget(app(const TAvatar(child: child), 3));
      expect(tester.widget<Text>(find.text('Explicit')), same(child));
      const custom = SizedBox(key: ValueKey('custom'), width: 12, height: 13);
      await tester.pumpWidget(app(const TNavBar(title: custom), 3));
      expect(
        tester.getSize(find.byKey(const ValueKey('custom'))),
        const Size(12, 13),
      );
      await tester.pumpWidget(
        app(const TAvatar(child: TText.rich(TextSpan(text: 'Rich'))), 3),
      );
      expect(paragraph(tester, find.byType(TAvatar)).strutStyle, isNull);
    },
  );

  for (final scale in [1.0, 2.0, 3.0]) {
    for (final td in [false, true]) {
      testWidgets(
        'avatar long and newline labels retain semantics $scale TText=$td',
        (tester) async {
          final handle = tester.ensureSemantics();
          for (final label in [
            'ABCDEFGHIJKLMN',
            '甲\n乙\n丙\n丁',
            '甲\r\n乙',
            '甲\u2028乙',
            '甲\u2029乙',
          ]) {
            await tester.pumpWidget(
              app(
                TAvatar(
                  size: TAvatarSize.small,
                  child: td ? TText(label) : Text(label),
                ),
                scale,
              ),
            );
            await tester.pumpAndSettle();
            final marker = find.byIcon(TIcons.ellipsis);
            if (marker.evaluate().isNotEmpty) {
              expect(marker, findsOneWidget);
              expect(
                (tester.getCenter(marker) -
                        tester.getCenter(find.byType(TAvatar)))
                    .distance,
                lessThan(.001),
              );
            } else {
              final p = paragraph(tester, find.byType(TAvatar));
              expect(
                p.text.toPlainText(includeSemanticsLabels: false),
                label.replaceAll(RegExp(r'[\r\n\u2028\u2029]+'), ' '),
              );
              expect(p.maxLines, 1);
              expect(p.overflow, TextOverflow.ellipsis);
              final natural = TextPainter(
                text: p.text,
                textDirection: p.textDirection,
                textScaler: p.textScaler,
                strutStyle: p.strutStyle,
                maxLines: 1,
              )..layout();
              expect(
                p.didExceedMaxLines,
                natural.width > p.size.width + .001,
                reason: '$label $scale TText=$td',
              );
              natural.dispose();
            }
            expect(tester.getSize(find.byType(TAvatar)), const Size.square(40));
            expect(find.bySemanticsLabel(label), findsOneWidget);
            expect(tester.takeException(), isNull);
          }
          handle.dispose();
        },
      );
    }
    testWidgets('long avatar cannot expand a 220dp list row $scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const SizedBox(
            width: 220,
            child: TCell(
              image: TAvatar(
                size: TAvatarSize.small,
                child: Text('ABCDEFGHIJKLMN'),
              ),
              title: Text('用户'),
            ),
          ),
          scale,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(TAvatar)), const Size.square(40));
      expect(tester.takeException(), isNull);
    });
  }

  for (final scale in [1.0, 2.0, 3.0]) {
    for (final td in [false, true]) {
      testWidgets(
        'standalone avatar icon centers and keeps explicit semantics $scale TText=$td',
        (tester) async {
          final handle = tester.ensureSemantics();
          const name = '完整的头像文案';
          final child = td
              ? const TText(
                  '按钮',
                  style: TextStyle(fontSize: 48, color: Colors.purple),
                  semanticsLabel: name,
                  semanticsIdentifier: 'avatar-label',
                )
              : const Text(
                  '按钮',
                  style: TextStyle(fontSize: 48, color: Colors.purple),
                  semanticsLabel: name,
                  semanticsIdentifier: 'avatar-label',
                );
          await tester.pumpWidget(
            app(TAvatar(size: TAvatarSize.small, child: child), scale),
          );
          await tester.pumpAndSettle();
          final marker = find.byIcon(TIcons.ellipsis);
          expect(marker, findsOneWidget);
          expect(tester.widget<Icon>(marker).color, Colors.purple);
          expect(tester.widget<Icon>(marker).semanticLabel, isNull);
          expect(
            (tester.getCenter(marker) - tester.getCenter(find.byType(TAvatar)))
                .distance,
            lessThan(.001),
          );
          expect(find.bySemanticsLabel(name), findsOneWidget);
          final semantics = tester.getSemantics(find.bySemanticsLabel(name));
          expect(semantics.identifier, 'avatar-label');
          expect(tester.getSize(find.byType(TAvatar)), const Size.square(40));
          expect(tester.takeException(), isNull);
          handle.dispose();
        },
      );
      testWidgets(
        'avatar prefix keeps native trailing ellipsis $scale TText=$td',
        (tester) async {
          final theme = testTheme().mergeExtension(
            const TAvatarThemeData(dimension: 160),
          );
          const label = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: Scaffold(
                  body: Center(
                    child: TAvatar(
                      child: td ? const TText(label) : const Text(label),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byIcon(TIcons.ellipsis), findsNothing);
          final p = paragraph(tester, find.byType(TAvatar));
          expect(p.text.toPlainText(), label);
          expect(p.overflow, TextOverflow.ellipsis);
          expect(p.didExceedMaxLines, isTrue);
          expect(
            p.textScaler.scale(p.text.style!.fontSize!) /
                p.text.style!.fontSize!,
            scale,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final td in [false, true]) {
    for (final shape in TAvatarShape.values) {
      testWidgets(
        'fractional-width two-character label fits at 1x without shrinking TText=$td $shape',
        (tester) async {
          // 28.6dp simulates fractional system-font advances slightly wider than
          // the former 28.284dp inscribed square, while fitting the actual circle.
          const style = TextStyle(letterSpacing: .3);
          await tester.pumpWidget(
            app(
              TAvatar(
                size: TAvatarSize.small,
                shape: shape,
                child: td
                    ? const TText('按钮', style: style)
                    : const Text('按钮', style: style),
              ),
              1,
            ),
          );
          await tester.pumpAndSettle();
          final avatar = find.byType(TAvatar);
          expect(tester.getSize(avatar), const Size.square(40));
          expect(find.byIcon(TIcons.ellipsis), findsNothing);
          final p = paragraph(tester, avatar);
          expect(p.text.toPlainText(), '按钮');
          expect(p.didExceedMaxLines, isFalse);
          expect(p.text.style!.fontSize, 14);
          expect(p.textScaler.scale(14), 14);
          final painter = TextPainter(
            text: p.text,
            textScaler: p.textScaler,
            textDirection: p.textDirection,
            maxLines: 1,
          )..layout();
          expect(painter.width, greaterThan(40 / math.sqrt2));
          final painted = MatrixUtils.transformRect(
            p.getTransformTo(tester.renderObject(avatar)),
            Offset.zero & p.size,
          );
          expect(painted.width, closeTo(p.size.width, .001));
          expect(painted.height, closeTo(p.size.height, .001));
          final outer = RRect.fromRectAndRadius(
            const Rect.fromLTWH(0, 0, 40, 40),
            Radius.circular(shape == TAvatarShape.circle ? 20 : 6),
          ).inflate(.01);
          for (final corner in [
            painted.topLeft,
            painted.topRight,
            painted.bottomLeft,
            painted.bottomRight,
          ]) {
            expect(outer.contains(corner), isTrue);
          }
          painter.dispose();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('avatar label ink is unchanged by outer circle clip', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0, 3.0]) {
      for (final td in [false, true]) {
        for (final label in [
          '按钮',
          '一二三',
          'A不aa',
          'かな',
          '확인',
          '12',
          'ABCDEFGHIJKLMN',
          '甲\n乙\n丙\n丁',
        ]) {
          final key = GlobalKey();
          const style = TextStyle(color: Color(0xffff0000));
          await tester.pumpWidget(
            app(
              RepaintBoundary(
                key: key,
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: TAvatar(
                    size: TAvatarSize.small,
                    child: td
                        ? TText(label, style: style)
                        : Text(label, style: style),
                  ),
                ),
              ),
              scale,
            ),
          );
          await tester.pumpAndSettle();
          Future<int?> redInk() => tester.runAsync(() async {
            final boundary =
                key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await boundary.toImage(pixelRatio: 3);
            final pixels = (await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            ))!;
            var red = 0;
            for (var i = 0; i < pixels.lengthInBytes; i += 4) {
              if (pixels.getUint8(i) > 160 &&
                  pixels.getUint8(i + 1) < 100 &&
                  pixels.getUint8(i + 2) < 100 &&
                  pixels.getUint8(i + 3) > 200) {
                red++;
              }
            }
            image.dispose();
            return red;
          });
          final clipped = await redInk();
          final clip = tester.renderObject<RenderClipRRect>(
            find
                .descendant(
                  of: find.byType(TAvatar),
                  matching: find.byType(ClipRRect),
                )
                .first,
          );
          clip.clipBehavior = Clip.none;
          await tester.pump();
          final unclipped = await redInk();
          expect(
            clipped,
            greaterThan(0),
            reason: '$label $scale TText=$td must paint visible ink',
          );
          expect(
            clipped,
            unclipped,
            reason: '$label $scale TText=$td must not lose ink to the circle',
          );
          expect(tester.takeException(), isNull);
        }
      }
    }
  });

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
        app(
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
        app(TTextLabelSlot(preserveMetrics: preserve, child: text), 3),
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
      app(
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
              textScaler: _NonlinearScaler(),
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
}

class _NonlinearScaler extends TextScaler {
  const _NonlinearScaler();
  @override
  double scale(double fontSize) => fontSize * (1 + fontSize / 10);
  @override
  double get textScaleFactor => scale(14) / 14;
}
