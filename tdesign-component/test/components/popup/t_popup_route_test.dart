import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/src/components/popup/t_popup.dart'
    show PopupShell;
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../helpers/popup_test_helpers.dart';
import '../../helpers/popup_test_resource.dart' show resetPopupTestResource;

void main() {
  tearDown(resetPopupTestResource);

  group('Popup 路由层行为（通过 TPopup.show 验证）', () {
    testWidgets('无蒙层 + modal=true 时阻断底层点击与滚动', (tester) async {
      final controller = ScrollController();
      var backgroundTapCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Theme(
            data: ThemeData(extensions: [TThemeData.defaultData()]),
            child: Scaffold(
              body: Builder(
                builder: (context) {
                  return Column(
                    children: [
                      ElevatedButton(
                        onPressed: () => backgroundTapCount++,
                        child: const Text('background button'),
                      ),
                      Expanded(
                        child: ListView.builder(
                          controller: controller,
                          itemCount: 30,
                          itemBuilder: (_, index) =>
                              SizedBox(height: 48, child: Text('item-$index')),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          TPopup.show(
                            context,
                            options: TPopupOptions.bottom(
                              height: 120,
                              overlay: const TPopupOverlayConfig(
                                showOverlay: false,
                                preventTap: true,
                              ),
                              child: const SizedBox(height: 60),
                            ),
                          );
                        },
                        child: const Text('open popup'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final backgroundButtonCenter = tester.getCenter(
        find.text('background button'),
      );
      final listDragStart = tester.getCenter(find.text('item-3'));

      await tester.tap(find.text('open popup'));
      await tester.pumpAndSettle();

      await tester.tapAt(backgroundButtonCenter);
      await tester.pump();
      expect(backgroundTapCount, 0);

      await tester.dragFrom(listDragStart, const Offset(0, -200));
      await tester.pump();
      expect(controller.offset, 0);
    });

    testWidgets('无蒙层 + modal=false 时允许底层点击与滚动', (tester) async {
      final controller = ScrollController();
      var backgroundTapCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Theme(
            data: ThemeData(extensions: [TThemeData.defaultData()]),
            child: Scaffold(
              body: Builder(
                builder: (context) {
                  return Column(
                    children: [
                      ElevatedButton(
                        onPressed: () => backgroundTapCount++,
                        child: const Text('background button'),
                      ),
                      Expanded(
                        child: ListView.builder(
                          controller: controller,
                          itemCount: 30,
                          itemBuilder: (_, index) =>
                              SizedBox(height: 48, child: Text('item-$index')),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          TPopup.show(
                            context,
                            options: TPopupOptions.bottom(
                              height: 120,
                              overlay: const TPopupOverlayConfig(
                                showOverlay: false,
                                preventTap: false,
                              ),
                              child: const SizedBox(height: 60),
                            ),
                          );
                        },
                        child: const Text('open popup'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final backgroundButtonCenter = tester.getCenter(
        find.text('background button'),
      );
      final listDragStart = tester.getCenter(find.text('item-3'));

      await tester.tap(find.text('open popup'));
      await tester.pumpAndSettle();

      await tester.tapAt(backgroundButtonCenter);
      await tester.pump();
      expect(backgroundTapCount, 1);

      await tester.dragFrom(listDragStart, const Offset(0, -200));
      await tester.pump();
      expect(controller.offset, greaterThan(0));
    });

    testWidgets('可见蒙层 + preventTap=false 时点击穿透且不触发蒙层回调', (tester) async {
      var backgroundTapCount = 0;
      var overlayTapCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Theme(
            data: ThemeData(extensions: [TThemeData.defaultData()]),
            child: Scaffold(
              body: Builder(
                builder: (context) {
                  return Column(
                    children: [
                      ElevatedButton(
                        onPressed: () => backgroundTapCount++,
                        child: const Text('background button'),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () {
                          TPopup.show(
                            context,
                            options: TPopupOptions.bottom(
                              height: 120,
                              overlay: TPopupOverlayConfig(
                                showOverlay: true,
                                preventTap: false,
                                closeOnClick: true,
                                onTap: () => overlayTapCount++,
                              ),
                              headerBuilder: null,
                              child: const SizedBox(height: 60),
                            ),
                          );
                        },
                        child: const Text('open popup'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final backgroundButtonCenter = tester.getCenter(
        find.text('background button'),
      );
      await tester.tap(find.text('open popup'));
      await tester.pumpAndSettle();

      await tester.tapAt(backgroundButtonCenter);
      await tester.pump();

      expect(backgroundTapCount, 1);
      expect(overlayTapCount, 0);
      expect(find.text('open popup'), findsOneWidget);
    });

    group('useSafeArea 安全区', () {
      testWidgets('Drawer 安全区背景属于侧边 Popup 的点击范围', (tester) async {
        const safeArea = kPopupTestMediaPadding;
        var overlayTaps = 0;
        await openPopup(
          tester,
          mediaPadding: safeArea,
          onPressed: () {
            showTDrawer(
              tester.element(find.text('open')),
              placement: TDrawerPlacement.left,
              drawer: const TDrawer(child: Text('drawer content')),
              onOverlayClick: () => overlayTaps++,
            );
          },
        );
        await tester.pumpAndSettle();

        final panel = findPopupPanelPositioned(tester);
        expect(panel.left, safeArea.left);
        expect(panel.top, 0);
        expect(panel.bottom, 0);

        final drawer = find.byType(TDrawer);
        final rect = tester.getRect(drawer);
        expect(rect.top, safeArea.top);
        expect(
          rect.bottom,
          tester.getSize(find.byType(Overlay)).height - safeArea.bottom,
        );
        await tester.tapAt(Offset(rect.center.dx, rect.top - 1));
        await tester.tapAt(Offset(rect.center.dx, rect.bottom + 1));
        expect(overlayTaps, 0);
        expect(drawer, findsOneWidget);

        await tester.tapAt(Offset(rect.right + 1, rect.center.dy));
        await tester.pumpAndSettle();
        expect(overlayTaps, 1);
        expect(drawer, findsNothing);
      });

      testWidgets('MediaQuery.padding 全零时 bottom 贴屏幕底', (tester) async {
        await openPopup(
          tester,
          mediaPadding: EdgeInsets.zero,
          onPressed: () {
            TPopup.show(
              tester.element(find.text('open')),
              options: TPopupOptions.bottom(
                height: 100,
                child: const SizedBox(height: 60),
              ),
            );
          },
        );
        await tester.pumpAndSettle();

        final positioned = findPopupPanelPositioned(tester);
        expect(positioned.bottom, 0);
      });

      for (final useSafeArea in [true, false]) {
        testWidgets('bottom 背景和点击范围贴底，内容按 useSafeArea=$useSafeArea 避让', (
          tester,
        ) async {
          const safeBottom = 34.0;
          const panelColor = Color(0xFF004488);
          const headerKey = ValueKey('header');
          const bodyKey = ValueKey('body');
          const panelHeight = 120.0;
          const headerHeight = 40.0;
          final contentInset = useSafeArea ? safeBottom : 0.0;
          var overlayTaps = 0;
          await openPopup(
            tester,
            mediaPadding: const EdgeInsets.only(top: 44, bottom: safeBottom),
            onPressed: () {
              TPopup.show(
                tester.element(find.text('open')),
                options: TPopupOptions.bottom(
                  height: panelHeight,
                  useSafeArea: useSafeArea,
                  backgroundColor: panelColor,
                  overlay: TPopupOverlayConfig(onTap: () => overlayTaps++),
                  headerBuilder: (_, _) =>
                      const SizedBox(key: headerKey, height: headerHeight),
                  child: const SizedBox.expand(key: bodyKey),
                ),
              );
            },
          );
          await tester.pumpAndSettle();

          final viewportHeight = tester.getSize(find.byType(Overlay)).height;
          final panel = find.byType(PopupShell);
          final header = tester.getRect(find.byKey(headerKey));
          final body = tester.getRect(find.byKey(bodyKey));
          expect(tester.getRect(panel).bottom, viewportHeight);
          expect(tester.getRect(panel).height, panelHeight + contentInset);
          expect(header.top, viewportHeight - contentInset - panelHeight);
          expect(header.height, headerHeight);
          expect(body.bottom, viewportHeight - contentInset);
          expect(body.height, panelHeight - headerHeight);
          expect(panel, paints..rrect(color: panelColor));

          await tester.tapAt(Offset(body.center.dx, viewportHeight - 1));
          expect(overlayTaps, 0);
          expect(panel, findsOneWidget);
          await tester.tapAt(Offset(body.center.dx, header.top - 1));
          await tester.pumpAndSettle();
          expect(overlayTaps, 1);
          expect(panel, findsNothing);
        });
      }

      testWidgets('bottom 默认贴屏幕底边', (tester) async {
        await openPopup(
          tester,
          mediaPadding: const EdgeInsets.only(bottom: 34),
          onPressed: () {
            TPopup.show(
              tester.element(find.text('open')),
              options: TPopupOptions.bottom(
                height: 120,
                child: const SizedBox(height: 60),
              ),
            );
          },
        );
        await tester.pumpAndSettle();

        final positioned = findPopupPanelPositioned(tester);
        expect(positioned.bottom, 0);
      });

      testWidgets('bottom 默认高度之外延伸底部安全区背景', (tester) async {
        const safeBottom = 34.0;
        await openPopup(
          tester,
          mediaPadding: const EdgeInsets.only(bottom: safeBottom),
          onPressed: () {
            TPopup.show(
              tester.element(find.text('open')),
              options: TPopupOptions.bottom(
                useSafeArea: true,
                child: const SizedBox(height: 80, width: 200),
              ),
            );
          },
        );
        await tester.pumpAndSettle();

        final positioned = findPopupPanelPositioned(tester);
        expect(positioned.bottom, 0);
        expect(positioned.height, 240 + safeBottom);
      });

      testWidgets('bottom 左右 inset 与底部安全区分别生效', (tester) async {
        const safeBottom = 34.0;
        await openPopup(
          tester,
          mediaPadding: const EdgeInsets.only(bottom: safeBottom),
          onPressed: () {
            TPopup.show(
              tester.element(find.text('open')),
              options: TPopupOptions.bottom(
                height: 160,
                inset: const TPopupBottomInset(left: 12, right: 20),
                useSafeArea: true,
                child: const SizedBox(height: 60),
              ),
            );
          },
        );
        await tester.pumpAndSettle();

        final positioned = findPopupPanelPositioned(tester);
        expect(positioned.bottom, 0);
        expect(positioned.left, 12);
        expect(positioned.right, 20);
        expect(positioned.height, 160 + safeBottom);
      });

      testWidgets('top 背景和点击范围贴顶，内容保留原位置', (tester) async {
        const safeTop = 44.0;
        const panelColor = Color(0xFF004488);
        const contentKey = ValueKey('top content');
        var overlayTaps = 0;
        await openPopup(
          tester,
          mediaPadding: const EdgeInsets.only(top: safeTop, bottom: 34),
          onPressed: () {
            TPopup.show(
              tester.element(find.text('open')),
              options: TPopupOptions.top(
                height: 100,
                inset: const TPopupTopInset(left: 12, right: 20),
                useSafeArea: true,
                backgroundColor: panelColor,
                overlay: TPopupOverlayConfig(onTap: () => overlayTaps++),
                child: const SizedBox.expand(key: contentKey),
              ),
            );
          },
        );
        await tester.pumpAndSettle();

        final panel = find.byType(PopupShell);
        final shell = tester.getRect(panel);
        final content = tester.getRect(find.byKey(contentKey));
        final width = tester.getSize(find.byType(Overlay)).width;
        expect(shell, Rect.fromLTRB(12, 0, width - 20, safeTop + 100));
        expect(content, Rect.fromLTRB(12, safeTop, width - 20, safeTop + 100));
        expect(panel, paints..rrect(color: panelColor));

        await tester.tapAt(Offset(shell.center.dx, 1));
        expect(overlayTaps, 0);
        expect(panel, findsOneWidget);
        await tester.tapAt(Offset(shell.center.dx, shell.bottom + 1));
        await tester.pumpAndSettle();
        expect(overlayTaps, 1);
        expect(panel, findsNothing);
      });

      testWidgets('top useSafeArea=false 时贴屏幕顶边', (tester) async {
        await openPopup(
          tester,
          mediaPadding: const EdgeInsets.only(top: 44),
          onPressed: () {
            TPopup.show(
              tester.element(find.text('open')),
              options: TPopupOptions.top(
                height: 100,
                useSafeArea: false,
                child: const SizedBox.expand(key: ValueKey('top content')),
              ),
            );
          },
        );
        await tester.pumpAndSettle();

        final positioned = findPopupPanelPositioned(tester);
        expect(positioned.top, 0);
        expect(positioned.height, 100);
        final content = tester.getRect(
          find.byKey(const ValueKey('top content')),
        );
        expect(content.top, 0);
        expect(content.height, 100);
      });

      testWidgets('top 不受 bottom padding 影响', (tester) async {
        await openPopup(
          tester,
          mediaPadding: const EdgeInsets.only(bottom: 50),
          onPressed: () {
            TPopup.show(
              tester.element(find.text('open')),
              options: TPopupOptions.top(
                height: 80,
                child: const SizedBox(height: 40),
              ),
            );
          },
        );
        await tester.pumpAndSettle();

        final positioned = findPopupPanelPositioned(tester);
        expect(positioned.top, 0);
      });

      testWidgets('bottom 不受 top padding 影响', (tester) async {
        await openPopup(
          tester,
          mediaPadding: const EdgeInsets.only(top: 50),
          onPressed: () {
            TPopup.show(
              tester.element(find.text('open')),
              options: TPopupOptions.bottom(
                height: 100,
                child: const SizedBox(height: 60),
              ),
            );
          },
        );
        await tester.pumpAndSettle();

        final positioned = findPopupPanelPositioned(tester);
        expect(positioned.bottom, 0);
      });

      testWidgets('left 上下安全区属于面板，内容保留原有避让', (tester) async {
        const contentKey = ValueKey('popup content');
        const panelColor = Color(0xFF004488);
        await openPopup(
          tester,
          mediaPadding: kPopupTestMediaPadding,
          onPressed: () {
            TPopup.show(
              tester.element(find.text('open')),
              options: TPopupOptions.left(
                width: 280,
                inset: const TPopupLeftInset(top: 8, bottom: 12),
                useSafeArea: true,
                backgroundColor: panelColor,
                child: const SizedBox.expand(key: contentKey),
              ),
            );
          },
        );
        await tester.pumpAndSettle();

        final positioned = findPopupPanelPositioned(tester);
        expect(positioned.left, 11);
        expect(positioned.top, 8);
        expect(positioned.bottom, 12);
        expect(positioned.width, 280);

        final content = find.byKey(contentKey);
        final viewportHeight = tester.getSize(find.byType(Overlay)).height;
        final contentRect = tester.getRect(content);
        expect(contentRect.top, 30);
        expect(viewportHeight - contentRect.bottom, 56);

        final shell = find.byType(PopupShell);
        expect(
          shell,
          paints..rect(
            rect: Offset.zero & tester.getSize(shell),
            color: panelColor,
          ),
        );

        await tester.tapAt(const Offset(150, 9));
        await tester.tapAt(Offset(150, viewportHeight - 13));
        await tester.pumpAndSettle();
        expect(content, findsOneWidget);

        await tester.tapAt(const Offset(150, 7));
        await tester.pumpAndSettle();
        expect(content, findsNothing);
      });

      testWidgets('left useSafeArea=false 时贴屏幕左缘', (tester) async {
        await openPopup(
          tester,
          mediaPadding: kPopupTestMediaPadding,
          onPressed: () {
            TPopup.show(
              tester.element(find.text('open')),
              options: TPopupOptions.left(
                width: 280,
                useSafeArea: false,
                child: const SizedBox(height: 120),
              ),
            );
          },
        );
        await tester.pumpAndSettle();

        final positioned = findPopupPanelPositioned(tester);
        expect(positioned.left, 0);
        expect(positioned.top, 0);
        expect(positioned.bottom, 0);
      });

      testWidgets('right 上下安全区属于面板，内容保留原有避让', (tester) async {
        const contentKey = ValueKey('popup content');
        const panelColor = Color(0xFF004488);
        await openPopup(
          tester,
          mediaPadding: kPopupTestMediaPadding,
          onPressed: () {
            TPopup.show(
              tester.element(find.text('open')),
              options: TPopupOptions.right(
                width: 260,
                inset: const TPopupRightInset(top: 5, bottom: 7),
                useSafeArea: true,
                backgroundColor: panelColor,
                child: const SizedBox.expand(key: contentKey),
              ),
            );
          },
        );
        await tester.pumpAndSettle();

        final positioned = findPopupPanelPositioned(tester);
        expect(positioned.right, 33);
        expect(positioned.top, 5);
        expect(positioned.bottom, 7);
        expect(positioned.width, 260);

        final content = find.byKey(contentKey);
        final viewportHeight = tester.getSize(find.byType(Overlay)).height;
        final contentRect = tester.getRect(content);
        expect(contentRect.top, 27);
        expect(viewportHeight - contentRect.bottom, 51);

        final shell = find.byType(PopupShell);
        expect(
          shell,
          paints..rect(
            rect: Offset.zero & tester.getSize(shell),
            color: panelColor,
          ),
        );

        await tester.tapAt(const Offset(650, 6));
        await tester.tapAt(Offset(650, viewportHeight - 8));
        await tester.pumpAndSettle();
        expect(content, findsOneWidget);

        await tester.tapAt(const Offset(300, 6));
        await tester.pumpAndSettle();
        expect(content, findsNothing);
      });

      testWidgets('right useSafeArea=false 时贴屏幕右缘', (tester) async {
        await openPopup(
          tester,
          mediaPadding: kPopupTestMediaPadding,
          onPressed: () {
            TPopup.show(
              tester.element(find.text('open')),
              options: TPopupOptions.right(
                width: 260,
                useSafeArea: false,
                child: const SizedBox(height: 120),
              ),
            );
          },
        );
        await tester.pumpAndSettle();

        final positioned = findPopupPanelPositioned(tester);
        expect(positioned.right, 0);
        expect(positioned.top, 0);
        expect(positioned.bottom, 0);
      });

      testWidgets('通用 TPopupOptions 指定 top 时仍应用安全区', (tester) async {
        const safeTop = 30.0;
        await openPopup(
          tester,
          mediaPadding: const EdgeInsets.only(top: safeTop),
          onPressed: () {
            TPopup.show(
              tester.element(find.text('open')),
              options: const TPopupOptions(
                placement: TPopupPlacement.top,
                height: 90,
                useSafeArea: true,
                child: SizedBox(height: 50),
              ),
            );
          },
        );
        await tester.pumpAndSettle();

        final positioned = findPopupPanelPositioned(tester);
        expect(positioned.top, 0);
        expect(positioned.height, 90 + safeTop);
      });

      testWidgets('center 显式开启时避让全部安全区', (tester) async {
        await openPopup(
          tester,
          mediaPadding: const EdgeInsets.only(bottom: 34, top: 44),
          onPressed: () {
            TPopup.show(
              tester.element(find.text('open')),
              options: TPopupOptions.center(
                width: 120,
                height: 120,
                closeBuilder: null,
                useSafeArea: true,
                child: const SizedBox(height: 80, width: 80),
              ),
            );
          },
        );
        await tester.pumpAndSettle();

        expect(find.byType(Positioned), findsOneWidget);
        final positioned = tester.widget<Positioned>(find.byType(Positioned));
        expect(positioned.left, 0);
        expect(positioned.top, 44);
        expect(positioned.right, 0);
        expect(positioned.bottom, 34);
      });

      testWidgets('center 在 useSafeArea=false 时仍为全屏 fill', (tester) async {
        await openPopup(
          tester,
          mediaPadding: kPopupTestMediaPadding,
          onPressed: () {
            TPopup.show(
              tester.element(find.text('open')),
              options: TPopupOptions.center(
                width: 100,
                height: 100,
                useSafeArea: false,
                closeBuilder: null,
                child: const SizedBox(height: 80, width: 80),
              ),
            );
          },
        );
        await tester.pumpAndSettle();

        expect(find.byType(Positioned), findsOneWidget);
        final positioned = tester.widget<Positioned>(find.byType(Positioned));
        expect(positioned.left, 0);
        expect(positioned.top, 0);
        expect(positioned.right, 0);
        expect(positioned.bottom, 0);
      });
    });

    testWidgets('fireCloseStart 仅上报一次关闭显隐变化', (tester) async {
      var closeCount = 0;
      late BuildContext hostContext;
      TPopupHandle? handle;

      await openPopup(
        tester,
        onPressed: () {
          hostContext = tester.element(find.text('open'));
          handle = TPopup.show(
            hostContext,
            options: TPopupOptions(
              placement: TPopupPlacement.bottom,
              height: 100,
              onVisibleChange: (visible, _) {
                if (!visible) {
                  closeCount++;
                }
              },
              child: const SizedBox(height: 60),
            ),
          );
        },
      );
      await tester.pumpAndSettle();
      handle!.close();
      await tester.pumpAndSettle();
      expect(closeCount, 1);
    });
  });
}
