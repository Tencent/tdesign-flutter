import 'package:flutter_test/flutter_test.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../helpers/component_golden_fonts.dart';

void main() {
  setUpAll(loadComponentGoldenFonts);

  for (final brightness in Brightness.values) {
    for (final direction in IconTextDirection.values) {
      testWidgets(
        'Toast short viewport ${direction.name} ${brightness.name}',
        (tester) async {
          final height = direction == IconTextDirection.horizontal
              ? 320.0
              : 400.0;
          tester.view.physicalSize = Size(984, (height + 28) * 3);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final anchors = List.generate(9, (_) => GlobalKey());
          final theme = componentGoldenTheme(brightness);
          await tester.pumpWidget(
            MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              home: Scaffold(
                body: ColoredBox(
                  color: theme.colorScheme.surface,
                  child: Column(
                    children: [
                      for (final placement in TToastPlacement.values)
                        Row(
                          children: [
                            for (final scale in [1.0, 2.0, 3.0])
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: Column(
                                  children: [
                                    SizedBox(
                                      height: 28,
                                      child: Center(
                                        child: Text(
                                          '${placement.name} / ${scale.toInt()}x',
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 320,
                                      height: height,
                                      child: MediaQuery(
                                        data: MediaQueryData(
                                          size: Size(320, height),
                                          textScaler: TextScaler.linear(scale),
                                        ),
                                        child: Overlay(
                                          initialEntries: [
                                            OverlayEntry(
                                              builder: (_) => SizedBox.expand(
                                                key:
                                                    anchors[placement.index *
                                                            3 +
                                                        scale.toInt() -
                                                        1],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
          for (final placement in TToastPlacement.values) {
            for (var scale = 1; scale <= 3; scale++) {
              final index = placement.index * 3 + scale - 1;
              TToast.showFail(
                '提交\n失败\n请再\n重试',
                context: anchors[index].currentContext!,
                direction: direction,
                placement: placement,
                maxLines: 4,
                duration: Duration.zero,
                toastId: 'viewport-$index',
              );
            }
          }
          await tester.pump();
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/toast_viewport_${direction.name}_${brightness.name}.png',
            ),
          );
          TToast.dismissAll();
          await tester.pump();
          await tester.pumpWidget(const SizedBox.shrink());
        },
        tags: 'golden',
      );
    }
  }
}
