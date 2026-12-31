import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../helpers/text_label_layout_fixture.dart';

void main() {
  setUpAll(loadLabelLayoutFonts);
  for (final scale in [1.0, 2.0, 3.0]) {
    for (final td in [false, true]) {
      for (final bold in [false, true]) {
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
                    labelLayoutApp(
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
                  final p = labelLayoutParagraph(tester, avatar);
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
    }
  }

  for (final scale in [1.0, 2.0, 3.0]) {
    testWidgets('list and bounded group use fixed avatar dimensions $scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        labelLayoutApp(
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

  testWidgets('avatar explicit typography fits without replacing scaler', (
    tester,
  ) async {
    for (final child in const <Widget>[
      Text(
        'A不aa',
        style: TextStyle(fontSize: 20, height: 1.4),
        textScaler: LabelLayoutNonlinearScaler(),
      ),
      TText(
        'A不aa',
        style: TextStyle(fontSize: 20, height: 1.4),
        textScaler: LabelLayoutNonlinearScaler(),
      ),
    ]) {
      await tester.pumpWidget(labelLayoutApp(TAvatar(child: child), 3));
      final marker = find.byIcon(TIcons.ellipsis);
      if (marker.evaluate().isNotEmpty) {
        expect(tester.widget<Icon>(marker).size, 60);
        expect(tester.getSize(find.byType(TAvatar)), const Size.square(48));
        continue;
      }
      final p = labelLayoutParagraph(tester, find.byType(TAvatar));
      expect(p.textScaler, isA<LabelLayoutNonlinearScaler>());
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
              labelLayoutApp(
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
              final p = labelLayoutParagraph(tester, find.byType(TAvatar));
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
        labelLayoutApp(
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
            labelLayoutApp(
              TAvatar(size: TAvatarSize.small, child: child),
              scale,
            ),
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
          final theme = labelLayoutTheme().mergeExtension(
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
          final p = labelLayoutParagraph(tester, find.byType(TAvatar));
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
            labelLayoutApp(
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
          final p = labelLayoutParagraph(tester, avatar);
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
            labelLayoutApp(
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
}
