import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/src/components/popup/t_popup.dart'
    show PopupShell;
import 'package:tdesign_flutter/tdesign_flutter.dart';

import 'package:tdesign_flutter_example/base/notification_center.dart';

import '../demo_page_test_utils.dart';
import 'picker_demo_test_spec.dart';

void main() {
  registerDemoStructureTests(pickerDemoPageTestSpec);

  testWidgets('all Picker code panels expose the live controlled composition', (
    tester,
  ) async {
    await pumpDemoPageAtPhoneViewport(
      tester,
      pickerDemoPageTestSpec,
      ThemeMode.light,
    );
    await tester.pumpAndSettle();
    TNotification.postNotification('onApiVisibleChange', {'apiVisible': true});
    await tester.pumpAndSettle();
    for (var index = 0; index < 4; index++) {
      final entry = find.text('code').at(index);
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      final markdown = tester.widget<Markdown>(find.byType(Markdown));
      expect(markdown.data, contains('return TCell('));
      expect(markdown.data, contains('TPickerPopup.show'));
      expect(markdown.data, contains('StatefulBuilder'));
      expect(markdown.data, contains('onConfirm(List<Object?>.of(draft))'));
      Navigator.of(tester.element(find.byType(Markdown))).pop();
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
    await disposeDemoPage(tester);
  }, tags: 'demo');

  for (final column in [0, 1, 2]) {
    testWidgets('area popup column $column keeps continuous drag and inertia', (
      tester,
    ) async {
      await pumpDemoPageAtPhoneViewport(
        tester,
        pickerDemoPageTestSpec,
        ThemeMode.light,
      );
      final trigger = find.byKey(const ValueKey('picker-area-trigger'));
      await tester.ensureVisible(trigger);
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      final panel = find.byKey(const ValueKey('picker-area-panel'));
      final wheel = find.byType(ListWheelScrollView).at(column);
      final controller =
          tester.widget<ListWheelScrollView>(wheel).controller!
              as FixedExtentScrollController;
      final initial = List<Object?>.of(tester.widget<TPicker>(panel).value);
      final gesture = await tester.startGesture(tester.getCenter(wheel));
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      final firstOffset = controller.offset;
      final firstValue = tester.widget<TPicker>(panel).value[column];
      expect(firstValue, isNot(initial[column]));
      await gesture.moveBy(const Offset(0, 40));
      await tester.pump();
      expect(
        tester.widget<ListWheelScrollView>(wheel).controller,
        same(controller),
      );
      expect(controller.offset, lessThan(firstOffset));
      expect(tester.widget<TPicker>(panel).value[column], isNot(firstValue));
      expect(
        tester.widget<TPicker>(panel).value.take(column),
        initial.take(column),
      );
      await gesture.up();
      await tester.pumpAndSettle();
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      expect(tester.widget<TPicker>(panel).value, initial);
      final flingController =
          tester.widget<ListWheelScrollView>(wheel).controller!
              as FixedExtentScrollController;
      await tester.fling(wheel, const Offset(0, 50), 600);
      await tester.pump(const Duration(milliseconds: 16));
      final releaseOffset = flingController.offset;
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        tester.widget<ListWheelScrollView>(wheel).controller,
        same(flingController),
      );
      expect(flingController.offset, lessThan(releaseOffset));
      await tester.pumpAndSettle();
      final draft = List<Object?>.of(tester.widget<TPicker>(panel).value);
      expect(draft[column], isNot(initial[column]));
      await tester.tap(find.text('确定'));
      await tester.pumpAndSettle();
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      expect(tester.widget<TPicker>(panel).value, draft);
      expect(tester.takeException(), isNull);
      await disposeDemoPage(tester);
    }, tags: 'demo');
  }

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('all Picker popups share the design geometry in ${mode.name}', (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.resetPadding);
      await pumpDemoPageAtPhoneViewport(tester, pickerDemoPageTestSpec, mode);
      const titles = {
        'city': '选择地区',
        'time': '选择时间',
        'area': '选择地区',
        'title': '选择地区',
        'without-title': null,
      };
      for (final entry in titles.entries) {
        final trigger = find.byKey(ValueKey('picker-${entry.key}-trigger'));
        await tester.ensureVisible(trigger);
        await tester.tap(trigger);
        await tester.pumpAndSettle();
        expect(
          tester
              .getBottomLeft(find.byKey(ValueKey('picker-${entry.key}-panel')))
              .dy,
          778,
          reason: '${entry.key} should avoid the bottom system inset',
        );
        expect(tester.getRect(find.byType(PopupShell)).bottom, 812);
        final wheel = find.byType(ListWheelScrollView).first;
        expect(tester.getSize(wheel).height, 200, reason: entry.key);
        expect(
          tester.widget<ListWheelScrollView>(wheel).itemExtent,
          40,
          reason: entry.key,
        );
        final tokens = tester.element(wheel).tTheme;
        final highlight = find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).color ==
                  tokens.bgColorSecondaryContainer,
        );
        expect(tester.getSize(highlight), const Size(343, 40));
        expect(tester.getCenter(highlight).dy, tester.getCenter(wheel).dy);
        final header = find.byType(TPopupHeader);
        expect(tester.getSize(header).height, TPopupHeader.headerHeight);
        if (entry.value case final title?) {
          final titleFinder = find.descendant(
            of: header,
            matching: find.text(title),
          );
          expect(titleFinder, findsOneWidget, reason: entry.key);
          final richTitle = find.descendant(
            of: titleFinder,
            matching: find.byType(RichText),
          );
          // null 与 TextDecoration.none 都表示最终不绘制下划线；
          // TText 解析后使用 inherit: false，可能省略这个默认字段。
          expect(
            tester.widget<RichText>(richTitle).text.style?.decoration ??
                TextDecoration.none,
            TextDecoration.none,
          );
        } else {
          expect(
            find.descendant(of: header, matching: find.byType(TText)),
            findsNWidgets(2),
          );
        }
        await tester.tap(find.text('取消'));
        await tester.pumpAndSettle();
      }
      await disposeDemoPage(tester);
    }, tags: 'demo');
  }

  testWidgets('area popup matches the Figma candidates around the selection', (
    tester,
  ) async {
    await pumpDemoPageAtPhoneViewport(
      tester,
      pickerDemoPageTestSpec,
      ThemeMode.light,
    );
    await tester.tap(find.byKey(const ValueKey('picker-area-trigger')));
    await tester.pumpAndSettle();
    final picker = tester.widget<TPicker>(
      find.byKey(const ValueKey('picker-area-panel')),
    );
    final roots = (picker.items as TPickerLinked).options;
    expect(roots.map((option) => option.label), ['天津', '北京', '广东', '湖南', '湖北']);
    final cities = roots[2].children;
    expect(cities.map((option) => option.label), [
      '广州',
      '韶关',
      '深圳',
      '珠海',
      '汕头',
    ]);
    expect(cities[2].children.map((option) => option.label), [
      '宝安区',
      '南山区',
      '福田区',
      '罗湖区',
      '光明区',
    ]);
    await disposeDemoPage(tester);
  }, tags: 'demo');

  testWidgets('picker drag drafts are cancelled or committed by the toolbar', (
    tester,
  ) async {
    await pumpDemoPageAtPhoneViewport(
      tester,
      pickerDemoPageTestSpec,
      ThemeMode.light,
    );
    final trigger = find.byKey(const ValueKey('picker-city-trigger'));
    String note() => tester
        .widgetList<Text>(
          find.descendant(of: trigger, matching: find.byType(Text)),
        )
        .map((text) => text.data ?? '')
        .join('|');
    final initial = note();
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(ListWheelScrollView).first,
      const Offset(0, 80),
    );
    await tester.pumpAndSettle();
    expect(note(), initial);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(note(), initial);
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(ListWheelScrollView).first,
      const Offset(0, 80),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(note(), isNot(initial));
    await disposeDemoPage(tester);
  }, tags: 'demo');

  testWidgets('Picker Demo follows the official trigger order', (tester) async {
    await pumpFullDemoPage(tester, pickerDemoPageTestSpec, ThemeMode.light);
    final keys = ['city', 'time', 'area', 'title', 'without-title'];
    final tops = keys
        .map(
          (id) =>
              tester.getTopLeft(find.byKey(ValueKey('picker-$id-trigger'))).dy,
        )
        .toList();
    expect(tops, orderedEquals([...tops]..sort()));
    await disposeDemoPage(tester);
  }, tags: 'demo');

  testWidgets('Picker popup title ownership stays in composition', (
    tester,
  ) async {
    await pumpFullDemoPage(tester, pickerDemoPageTestSpec, ThemeMode.light);
    await tester.tap(find.byKey(const ValueKey('picker-title-trigger')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(TPopupHeader),
        matching: find.text('选择地区'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('picker-title-panel')), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('picker-without-title-trigger')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('picker-without-title-panel')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(TPopupHeader),
        matching: find.text('选择地区'),
      ),
      findsNothing,
    );
    await disposeDemoPage(tester);
  }, tags: 'demo');

  testWidgets('Picker popup is controlled until confirm', (tester) async {
    await pumpFullDemoPage(tester, pickerDemoPageTestSpec, ThemeMode.light);
    final trigger = find.byKey(const ValueKey('picker-city-trigger'));
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    final panel = find.byKey(const ValueKey('picker-city-panel'));
    tester.widget<TPicker>(panel).onChanged!(
      const TPickerValue(
        selectedOptions: [TPickerOption(label: '上海市', value: 'shanghai')],
        indexes: [1],
      ),
    );
    await tester.pump();
    expect(
      find.descendant(of: trigger, matching: find.text('深圳市')),
      findsOneWidget,
    );
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: trigger, matching: find.text('上海市')),
      findsOneWidget,
    );
    await disposeDemoPage(tester);
  }, tags: 'demo');
}
