import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../helpers/component_golden_fonts.dart';

const _fourLines = '提交\n失败\n请再\n重试';
const _longMessage = '提交失败请检查网络连接后重试';

typedef _Scene = ({
  String title,
  String message,
  double scale,
  TToastPlacement placement,
  int? maxLines,
});

void main() {
  setUpAll(loadComponentGoldenFonts);
  testWidgets('Toast full and ellipsized viewport matrix', (tester) async {
    final rows = [
      for (final placement in TToastPlacement.values)
        [
          for (final scale in [1.0, 2.0, 3.0])
            (
              title: '${placement.name} / ${scale.toInt()}x',
              message: _fourLines,
              scale: scale,
              placement: placement,
              maxLines: 4,
            ),
        ],
      <_Scene>[
        (
          title: 'default / 1x / width ellipsis',
          message: _longMessage,
          scale: 1,
          placement: TToastPlacement.middle,
          maxLines: null,
        ),
        (
          title: 'auto wrap / 3x / max 3',
          message: _longMessage,
          scale: 3,
          placement: TToastPlacement.middle,
          maxLines: 3,
        ),
        (
          title: 'newline / 3x / max 3',
          message: _fourLines,
          scale: 3,
          placement: TToastPlacement.middle,
          maxLines: 3,
        ),
      ],
    ];

    final variants = [
      for (final brightness in Brightness.values)
        for (final direction in IconTextDirection.values)
          (brightness: brightness, direction: direction),
    ];
    double fullHeight(IconTextDirection direction) =>
        direction == IconTextDirection.horizontal ? 320 : 400;
    double overflowHeight(IconTextDirection direction) =>
        direction == IconTextDirection.horizontal ? 260 : 320;
    double panelHeight(IconTextDirection direction) =>
        (fullHeight(direction) + 28) * 3 + overflowHeight(direction) + 28;
    final scenes = rows.expand((row) => row).toList();
    final anchors = [
      for (final _ in variants)
        List.generate(scenes.length, (_) => GlobalKey()),
    ];
    final panels = [for (final _ in variants) GlobalKey()];
    tester.view.physicalSize = Size(
      984,
      variants.fold<double>(
        0,
        (total, variant) => total + panelHeight(variant.direction),
      ),
    );
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Column(
          children: [
            for (var variant = 0; variant < variants.length; variant++)
              SizedBox(
                width: 984,
                height: panelHeight(variants[variant].direction),
                child: RepaintBoundary(
                  key: panels[variant],
                  child: Theme(
                    data: componentGoldenTheme(variants[variant].brightness),
                    child: Scaffold(
                      body: Column(
                        children: [
                          for (var row = 0; row < rows.length; row++)
                            Row(
                              children: [
                                for (
                                  var column = 0;
                                  column < rows[row].length;
                                  column++
                                )
                                  _viewport(
                                    rows[row][column],
                                    anchors[variant][row * 3 + column],
                                    row == 3
                                        ? overflowHeight(
                                            variants[variant].direction,
                                          )
                                        : fullHeight(
                                            variants[variant].direction,
                                          ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    // Batch all states in one host build and render pass; retain four snapshots.
    for (var variant = 0; variant < variants.length; variant++) {
      for (var index = 0; index < scenes.length; index++) {
        final scene = scenes[index];
        TToast.showFail(
          scene.message,
          context: anchors[variant][index].currentContext!,
          direction: variants[variant].direction,
          placement: scene.placement,
          maxLines: scene.maxLines,
          duration: Duration.zero,
          toastId: 'viewport-$variant-$index',
        );
      }
    }
    await tester.pump();
    for (var variant = 0; variant < variants.length; variant++) {
      final state = variants[variant];
      await expectLater(
        find.byKey(panels[variant]),
        matchesGoldenFile(
          'goldens/toast_viewport_${state.direction.name}_${state.brightness.name}.png',
        ),
      );
    }
    TToast.dismissAll();
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
  }, tags: 'golden');
}

Widget _viewport(_Scene scene, Key anchor, double height) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 4),
  child: Column(
    children: [
      SizedBox(
        height: 28,
        child: Center(
          child: Text(scene.title, style: const TextStyle(fontSize: 14)),
        ),
      ),
      SizedBox(
        width: 320,
        height: height,
        child: MediaQuery(
          data: MediaQueryData(
            size: Size(320, height),
            textScaler: TextScaler.linear(scene.scale),
          ),
          child: Overlay(
            initialEntries: [
              OverlayEntry(builder: (_) => SizedBox.expand(key: anchor)),
            ],
          ),
        ),
      ),
    ],
  ),
);
