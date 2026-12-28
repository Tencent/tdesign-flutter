import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

void main() {
  requiredMarkerOwnershipTests();
  Widget app(Widget child, {TCellThemeData? cellTheme}) {
    var theme = TThemeBuilder.light(TThemeData.defaultData());
    if (cellTheme != null) {
      theme = theme.mergeExtension(cellTheme);
    }
    return MaterialApp(
      theme: theme,
      home: Scaffold(body: child),
    );
  }

  group('TCell', () {
    for (final nativeText in [false, true]) {
      testWidgets('局部 Theme 只改颜色，保留各插槽字体 Token（原生=$nativeText）', (
        tester,
      ) async {
        Widget text(String value) => nativeText ? Text(value) : TText(value);
        final token = TThemeData.defaultData();
        await tester.pumpWidget(
          app(
            TCellGroup(
              title: text('组标题'),
              cells: [
                TCell(
                  title: text('标题'),
                  subtitle: text('副标题'),
                  note: text('说明'),
                  required: true,
                ),
                TCell(note: text('独立说明')),
              ],
            ),
            cellTheme: const TCellThemeData(
              titleStyle: TextStyle(color: Colors.red),
              subtitleStyle: TextStyle(color: Colors.green),
              noteStyle: TextStyle(color: Colors.blue),
              groupTitleStyle: TextStyle(color: Colors.purple),
              requiredStyle: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final entry in [
          ('标题', token.fontBodyLarge!, Colors.red),
          ('副标题', token.fontBodyMedium!, Colors.green),
          ('说明', token.fontBodyLarge!, Colors.blue),
          ('独立说明', token.fontBodyLarge!, Colors.blue),
          ('组标题', token.fontBodyMedium!, Colors.purple),
        ]) {
          final finder = find.text(entry.$1);
          final style = nativeText
              ? DefaultTextStyle.of(tester.element(finder)).style
              : tester.widget<Text>(finder).style!;
          expect(style.color, entry.$3);
          expect(style.fontSize, entry.$2.size);
          expect(style.height, entry.$2.height);
          expect(style.fontWeight, entry.$2.fontWeight);
        }
        expect(
          tester.widget<Text>(find.text(' *')).style?.color,
          token.errorColor,
        );
      });
    }

    testWidgets('单一 Widget 槽位完整渲染', (tester) async {
      await tester.pumpWidget(
        app(
          const TCell(
            image: Icon(Icons.image),
            prefix: Icon(Icons.star),
            title: Text('Title'),
            subtitle: Text('Subtitle'),
            note: Text('Note'),
            trailing: Icon(Icons.more_horiz),
            arrow: true,
            required: true,
          ),
        ),
      );
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Subtitle'), findsOneWidget);
      expect(find.text('Note'), findsOneWidget);
      expect(find.text(' *'), findsOneWidget);
      expect(find.byType(Icon), findsNWidgets(4));
    });

    testWidgets('无回调时不创建 GestureDetector', (tester) async {
      await tester.pumpWidget(app(const TCell(title: Text('Static'))));
      expect(find.byType(GestureDetector), findsNothing);
    });

    testWidgets('点击和长按回调', (tester) async {
      var taps = 0;
      var longPresses = 0;
      await tester.pumpWidget(
        app(
          TCell(
            title: const Text('Interactive'),
            onTap: () => taps++,
            onLongPress: () => longPresses++,
          ),
        ),
      );
      await tester.tap(find.text('Interactive'));
      await tester.longPress(find.text('Interactive'));
      expect(taps, 1);
      expect(longPresses, 1);
    });

    testWidgets('按压反馈切换背景色', (tester) async {
      final gesture = await tester.startGesture(const Offset(20, 20));
      await tester.pumpWidget(
        app(
          TCell(title: const Text('Press'), onTap: () {}),
          cellTheme: const TCellThemeData(
            backgroundColor: Colors.white,
            pressedColor: Colors.red,
          ),
        ),
      );
      await gesture.cancel();
      final down = await tester.startGesture(
        tester.getCenter(find.text('Press')),
      );
      await tester.pump();
      final containers = tester.widgetList<Container>(find.byType(Container));
      expect(
        containers.any(
          (widget) =>
              (widget.decoration as BoxDecoration?)?.color == Colors.red,
        ),
        isTrue,
      );
      await down.up();
      await tester.pump();
    });

    testWidgets('enableFeedback=false 不切换按压背景', (tester) async {
      await tester.pumpWidget(
        app(
          TCell(
            title: const Text('No feedback'),
            enableFeedback: false,
            onTap: () {},
          ),
          cellTheme: const TCellThemeData(pressedColor: Colors.red),
        ),
      );
      final down = await tester.startGesture(
        tester.getCenter(find.text('No feedback')),
      );
      await tester.pump();
      final containers = tester.widgetList<Container>(find.byType(Container));
      expect(
        containers.any(
          (widget) =>
              (widget.decoration as BoxDecoration?)?.color == Colors.red,
        ),
        isFalse,
      );
      await down.up();
    });

    for (final align in TCellAlign.values) {
      testWidgets('${align.name} 对齐可渲染', (tester) async {
        await tester.pumpWidget(
          app(TCell(title: Text(align.name), align: align)),
        );
        expect(find.text(align.name), findsOneWidget);
      });
    }

    testWidgets('实例控制对齐，Theme 提供高度、边框和文字样式', (tester) async {
      await tester.pumpWidget(
        app(
          const TCell(
            title: Text('Theme title'),
            subtitle: Text('Theme subtitle'),
            note: Text('Theme note'),
            arrow: true,
            required: true,
            align: TCellAlign.top,
          ),
          cellTheme: const TCellThemeData(
            titleStyle: TextStyle(fontSize: 18),
            requiredStyle: TextStyle(color: Colors.red),
            subtitleStyle: TextStyle(fontSize: 13),
            noteStyle: TextStyle(fontSize: 12),
            arrowColor: Colors.green,
            borderColor: Colors.blue,
            backgroundColor: Colors.white,
            padding: EdgeInsets.all(8),
            showBottomBorder: true,
            height: 80,
          ),
        ),
      );
      expect(tester.getSize(find.byType(TCell)), const Size(800, 80));
    });

    testWidgets('TText 标题继承 TCellThemeData.titleStyle', (tester) async {
      const title = 'Cell TText title';
      await tester.pumpWidget(
        app(
          const TCell(title: TText(title)),
          cellTheme: const TCellThemeData(
            titleStyle: TextStyle(
              color: Colors.deepPurple,
              fontSize: 18,
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );

      final text = tester.widget<Text>(find.text(title));
      expect(text.style?.color, Colors.deepPurple);
      expect(text.style?.fontSize, 18);
      expect(text.style?.height, 1.5);
      expect(text.style?.fontWeight, FontWeight.w600);
    });

    testWidgets('TText 副标题与说明采用各自组件样式，实例样式优先', (tester) async {
      await tester.pumpWidget(
        app(
          const TCell(
            title: TText('标题'),
            subtitle: TText('副标题'),
            note: TText('说明', style: TextStyle(color: Colors.orange)),
          ),
          cellTheme: const TCellThemeData(
            subtitleStyle: TextStyle(color: Colors.purple, fontSize: 13),
            noteStyle: TextStyle(color: Colors.blue, fontSize: 15),
          ),
        ),
      );

      final subtitle = tester.widget<Text>(find.text('副标题'));
      final note = tester.widget<Text>(find.text('说明'));
      expect(subtitle.style?.color, Colors.purple);
      expect(subtitle.style?.fontSize, 13);
      expect(note.style?.color, Colors.orange);
      expect(note.style?.fontSize, 15);
    });

    testWidgets('trailing 可展示较小字号的普通正文值', (tester) async {
      const value = 'Selected value';
      final token = TThemeData.defaultData();
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => TCell(
              title: const TText('Select'),
              trailing: Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ),
        ),
      );

      final text = tester.widget<Text>(find.text(value));
      expect(text.style?.fontSize, token.fontBodyMedium?.size);
      expect(text.style?.color, token.textColorPrimary);
      expect(text.style?.color, isNot(token.textColorDisabled));
    });

    testWidgets('默认标题不继承外层粗体', (tester) async {
      const title = 'Normal cell title';
      await tester.pumpWidget(
        app(
          const DefaultTextStyle(
            style: TextStyle(fontWeight: FontWeight.w700),
            child: TCell(title: TText(title)),
          ),
        ),
      );

      final text = tester.widget<Text>(find.text(title));
      expect(text.style?.fontWeight, FontWeight.w400);
    });

    testWidgets('note 插槽在 LTR 中贴近箭头或内容末端', (tester) async {
      const badgeCellKey = ValueKey('badge-cell');
      const badgeKey = ValueKey('badge-note');
      const switchCellKey = ValueKey('switch-cell');
      const switchKey = ValueKey('switch-note');
      const noteOnlyCellKey = ValueKey('note-only-cell');
      const noteOnlyKey = ValueKey('note-only');

      await tester.pumpWidget(
        app(
          SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const TCell(
                  key: badgeCellKey,
                  title: Text('Badge'),
                  note: TBadge(key: badgeKey, label: '16'),
                  arrow: true,
                ),
                TCell(
                  key: switchCellKey,
                  title: const Text('Switch'),
                  note: TSwitch(key: switchKey, value: true, onChanged: (_) {}),
                ),
                const TCell(
                  key: noteOnlyCellKey,
                  note: SizedBox(key: noteOnlyKey, width: 200, height: 20),
                ),
              ],
            ),
          ),
        ),
      );

      final badgeCellRect = tester.getRect(find.byKey(badgeCellKey));
      final badgeRect = tester.getRect(find.byKey(badgeKey));
      final arrowRect = tester.getRect(
        find.descendant(
          of: find.byKey(badgeCellKey),
          matching: find.byType(Icon),
        ),
      );
      expect(badgeCellRect.right - arrowRect.right, 16);
      expect(arrowRect.left - badgeRect.right, 4);

      final switchCellRect = tester.getRect(find.byKey(switchCellKey));
      final switchRect = tester.getRect(find.byKey(switchKey));
      expect(switchCellRect.right - switchRect.right, 16);

      final noteOnlyCellRect = tester.getRect(find.byKey(noteOnlyCellKey));
      final noteOnlyRect = tester.getRect(find.byKey(noteOnlyKey));
      expect(noteOnlyRect.width, 200);
      expect(noteOnlyCellRect.right - noteOnlyRect.right, 16);
    });

    testWidgets('note 插槽在 RTL 中贴近逻辑末端箭头', (tester) async {
      const cellKey = ValueKey('rtl-cell');
      const noteKey = ValueKey('rtl-note');

      await tester.pumpWidget(
        app(
          const Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              width: 320,
              child: TCell(
                key: cellKey,
                title: Text('Title'),
                note: SizedBox(key: noteKey, width: 40, height: 20),
                arrow: true,
              ),
            ),
          ),
        ),
      );

      final cellRect = tester.getRect(find.byKey(cellKey));
      final noteRect = tester.getRect(find.byKey(noteKey));
      final arrowRect = tester.getRect(
        find.descendant(of: find.byKey(cellKey), matching: find.byType(Icon)),
      );
      expect(arrowRect.left - cellRect.left, 16);
      expect(noteRect.left - arrowRect.right, 4);
    });

    testWidgets('默认文本使用 token 字体并限制横向溢出', (tester) async {
      const title = 'Very long title that should stay on one visual line';
      const subtitle = 'Subtitle keeps its natural wrapping behavior';
      const note = 'Very long note that should ellipsize';

      await tester.pumpWidget(
        app(
          const SizedBox(
            width: 180,
            child: TCell(
              title: Text(title),
              subtitle: Text(subtitle),
              note: Text(note),
              arrow: true,
            ),
          ),
        ),
      );

      final titleStyle = DefaultTextStyle.of(tester.element(find.text(title)));
      final token = TThemeData.defaultData();
      expect(titleStyle.maxLines, 1);
      expect(titleStyle.overflow, TextOverflow.ellipsis);
      expect(titleStyle.softWrap, isFalse);
      expect(titleStyle.style.fontSize, token.fontBodyLarge?.size);
      expect(titleStyle.style.height, token.fontBodyLarge?.height);

      final noteStyle = DefaultTextStyle.of(tester.element(find.text(note)));
      expect(noteStyle.maxLines, 1);
      expect(noteStyle.overflow, TextOverflow.ellipsis);
      expect(noteStyle.softWrap, isFalse);
      expect(noteStyle.style.fontSize, token.fontBodyLarge?.size);
      expect(noteStyle.style.height, token.fontBodyLarge?.height);

      final subtitleStyle = DefaultTextStyle.of(
        tester.element(find.text(subtitle)),
      );
      expect(subtitleStyle.maxLines, isNull);
      expect(subtitleStyle.style.fontSize, token.fontBodyMedium?.size);
      expect(subtitleStyle.style.height, token.fontBodyMedium?.height);
      expect(tester.takeException(), isNull);
    });

    testWidgets('note 优先使用内容宽度且保留标题空间', (tester) async {
      const address = '广东 深圳 南山区 粤海街道';
      await tester.pumpWidget(
        app(
          const SizedBox(
            width: 375,
            child: TCell(title: Text('选择地区'), note: Text(address), arrow: true),
          ),
        ),
      );

      final paragraph = tester.renderObject<RenderParagraph>(
        find.text(address),
      );
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(find.text('选择地区'), findsOneWidget);
    });

    testWidgets('显式 Text 配置可覆盖默认单行限制', (tester) async {
      const title = 'Explicitly multiline title';

      await tester.pumpWidget(
        app(
          const TCell(
            title: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.clip,
              softWrap: true,
            ),
          ),
        ),
      );

      final text = tester.widget<Text>(find.text(title));
      expect(text.maxLines, 2);
      expect(text.overflow, TextOverflow.clip);
      expect(text.softWrap, isTrue);
    });
  });

  group('TCellGroup', () {
    const cells = [TCell(title: Text('A')), TCell(title: Text('B'))];

    testWidgets('渲染标题、cells 和默认分隔线', (tester) async {
      await tester.pumpWidget(
        app(const TCellGroup(title: Text('Group'), cells: cells)),
      );
      expect(find.text('Group'), findsOneWidget);
      expect(find.byType(TCell), findsNWidgets(2));
      expect(find.byType(Divider), findsOneWidget);
    });

    testWidgets('builder 包装指定 cell', (tester) async {
      await tester.pumpWidget(
        app(
          TCellGroup(
            cells: cells,
            builder: (_, cell, index) =>
                KeyedSubtree(key: ValueKey('cell-$index'), child: cell),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('cell-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('cell-1')), findsOneWidget);
    });

    testWidgets('card 形态仅由实例选择', (tester) async {
      await tester.pumpWidget(
        app(
          const TCellGroup(variant: TCellGroupVariant.card, cells: cells),
          cellTheme: const TCellThemeData(
            cardBorderRadius: BorderRadius.all(Radius.circular(6)),
            cardPadding: EdgeInsets.all(4),
          ),
        ),
      );
      expect(find.byType(TCellGroup), findsOneWidget);
    });

    testWidgets('card 描边贴合单元格圆角并保留原有布局', (tester) async {
      const radius = BorderRadius.all(Radius.circular(12));
      const groupKey = ValueKey('card-group');
      const cellKey = ValueKey('card-cell');
      const cellColor = Colors.amber;

      for (final padding in <EdgeInsets?>[
        null,
        EdgeInsets.zero,
        const EdgeInsets.fromLTRB(8, 4, 20, 6),
      ]) {
        for (final bordered in [false, true]) {
          await tester.pumpWidget(
            app(
              const TCellGroup(
                key: groupKey,
                variant: TCellGroupVariant.card,
                cells: [TCell(key: cellKey, title: Text('Card'))],
              ),
              cellTheme: TCellThemeData(
                cardPadding: padding,
                cardBorderRadius: radius,
                groupBordered: bordered,
                groupBorderColor: Colors.red,
                backgroundColor: cellColor,
              ),
            ),
          );
          await tester.pumpAndSettle();

          final group = find.byKey(groupKey);
          final cardBorder = find.descendant(
            of: group,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is DecoratedBox &&
                  (widget.decoration as BoxDecoration).borderRadius == radius,
            ),
          );
          final groupRect = tester.getRect(group);
          final cellRect = tester.getRect(find.byKey(cellKey));
          final insets = padding ?? const EdgeInsets.symmetric(horizontal: 16);
          final stroke = bordered ? 1.0 : 0.0;

          expect(
            cellRect,
            Rect.fromLTRB(
              groupRect.left + insets.left + stroke,
              groupRect.top + insets.top + stroke,
              groupRect.right - insets.right - stroke,
              groupRect.bottom - insets.bottom - stroke,
            ),
          );
          final cellClip = find.descendant(
            of: group,
            matching: find.byType(ClipRRect),
          );
          expect(tester.getRect(cellClip), cellRect);
          expect(tester.widget<ClipRRect>(cellClip).borderRadius, radius);
          if (bordered) {
            final borderBox = tester.widget<DecoratedBox>(cardBorder);
            final decoration = borderBox.decoration as BoxDecoration;
            expect(tester.getRect(cardBorder), cellRect);
            expect(borderBox.position, DecorationPosition.foreground);
            expect(decoration.border, Border.all(color: Colors.red));
            expect(decoration.color, isNull);
            expect(
              find.descendant(of: cardBorder, matching: cellClip),
              findsOneWidget,
            );
          } else {
            expect(cardBorder, findsNothing);
          }
          expect(
            find.descendant(
              of: find.byKey(cellKey),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is DecoratedBox &&
                    (widget.decoration as BoxDecoration).color == cellColor,
              ),
            ),
            findsOneWidget,
          );
        }
      }
    });

    testWidgets('Theme 控制组边框、末尾分隔线和标题', (tester) async {
      await tester.pumpWidget(
        app(
          const TCellGroup(title: Text('Group'), cells: cells),
          cellTheme: const TCellThemeData(
            groupBordered: true,
            showLastDivider: true,
            groupBorderColor: Colors.red,
            groupTitleStyle: TextStyle(fontSize: 20),
            titlePadding: EdgeInsets.all(3),
          ),
        ),
      );
      expect(find.byType(Divider), findsNWidgets(2));
    });

    testWidgets('组标题默认使用 token 字体并限制横向溢出', (tester) async {
      const title = 'Very long cell group title that should not overflow';

      await tester.pumpWidget(
        app(
          const SizedBox(
            width: 120,
            child: TCellGroup(title: Text(title), cells: cells),
          ),
        ),
      );

      final token = TThemeData.defaultData();
      final titleStyle = DefaultTextStyle.of(tester.element(find.text(title)));
      expect(titleStyle.maxLines, 1);
      expect(titleStyle.overflow, TextOverflow.ellipsis);
      expect(titleStyle.softWrap, isFalse);
      expect(titleStyle.style.fontSize, token.fontBodyMedium?.size);
      expect(titleStyle.style.height, token.fontBodyMedium?.height);
      expect(tester.takeException(), isNull);
    });

    testWidgets('scrollable 使用 ListView 并占满约束', (tester) async {
      await tester.pumpWidget(
        app(
          const SizedBox(
            height: 160,
            child: TCellGroup(scrollable: true, cells: cells),
          ),
        ),
      );
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('有界高度时 scrollable 撑满剩余空间并可滚动', (tester) async {
      await tester.pumpWidget(
        app(
          const SizedBox(
            height: 160,
            child: TCellGroup(scrollable: true, cells: cells),
          ),
        ),
      );
      final listView = tester.widget<ListView>(find.byType(ListView));
      expect(listView.shrinkWrap, isFalse);
      // 垂直 ListView 未显式指定 physics 时，框架默认为 AlwaysScrollableScrollPhysics。
      expect(listView.physics, isNot(isA<NeverScrollableScrollPhysics>()));
      expect(tester.takeException(), isNull);
    });

    testWidgets('scrollable 放进 SingleChildScrollView 不触发布局异常', (tester) async {
      await tester.pumpWidget(
        app(
          const SingleChildScrollView(
            child: TCellGroup(scrollable: true, cells: cells),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(TCell), findsNWidgets(2));
      // 无界高度下降级为按内容高度，且不参与嵌套滚动。
      final listView = tester.widget<ListView>(find.byType(ListView));
      expect(listView.shrinkWrap, isTrue);
      expect(listView.physics, isA<NeverScrollableScrollPhysics>());
    });

    testWidgets('scrollable 放进 Column 不触发布局异常', (tester) async {
      await tester.pumpWidget(
        app(
          const Column(children: [TCellGroup(scrollable: true, cells: cells)]),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(TCell), findsNWidgets(2));
    });

    testWidgets('非 scrollable 保留空组的固有尺寸布局', (tester) async {
      await tester.pumpWidget(
        app(
          const Center(
            child: IntrinsicHeight(child: TCellGroup(cells: [])),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(TCellGroup)).height, 0);
    });

    testWidgets('非 scrollable 保留自定义 builder 的固有尺寸布局', (tester) async {
      await tester.pumpWidget(
        app(
          Center(
            child: IntrinsicHeight(
              child: TCellGroup(
                cells: cells,
                builder: (_, cell, index) =>
                    SizedBox(height: 40, child: Text('custom-$index')),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('custom-0'), findsOneWidget);
      expect(find.text('custom-1'), findsOneWidget);
      expect(tester.getSize(find.byType(TCellGroup)).height, 80.5);
    });

    testWidgets('有界高度下拖动实际滚动内部列表', (tester) async {
      await tester.pumpWidget(
        app(
          SizedBox(
            height: 160,
            child: TCellGroup(
              scrollable: true,
              title: const Text('Group'),
              cells: List.generate(
                30,
                (index) => TCell(title: Text('row-$index')),
              ),
            ),
          ),
        ),
      );
      final scrollable = tester.state<ScrollableState>(find.byType(Scrollable));
      expect(scrollable.position.pixels, 0);
      expect(scrollable.position.maxScrollExtent, greaterThan(0));
      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(scrollable.position.pixels, greaterThan(0));
      expect(find.text('Group'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('无界高度下拖动 cells 由外层容器滚动', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(
          SingleChildScrollView(
            controller: controller,
            child: TCellGroup(
              scrollable: true,
              cells: List.generate(
                30,
                (index) => TCell(title: Text('row-$index')),
              ),
            ),
          ),
        ),
      );
      final inner = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(controller.offset, 0);
      await tester.drag(find.text('row-2'), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(0));
      expect(inner.position.pixels, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('非 scrollable 时行为不变', (tester) async {
      await tester.pumpWidget(
        app(const TCellGroup(title: Text('Group'), cells: cells)),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(ListView), findsNothing);
      expect(find.byType(TCell), findsNWidgets(2));
    });
  });

  group('TCellThemeData', () {
    const a = TCellThemeData(
      titleStyle: TextStyle(fontSize: 10),
      requiredStyle: TextStyle(fontSize: 11),
      subtitleStyle: TextStyle(fontSize: 12),
      noteStyle: TextStyle(fontSize: 13),
      groupTitleStyle: TextStyle(fontSize: 14),
      arrowColor: Colors.red,
      borderColor: Colors.blue,
      groupBorderColor: Colors.green,
      backgroundColor: Colors.white,
      pressedColor: Colors.black,
      padding: EdgeInsets.all(2),
      cardBorderRadius: BorderRadius.all(Radius.circular(2)),
      cardPadding: EdgeInsets.all(3),
      titlePadding: EdgeInsets.all(4),
      showBottomBorder: true,
      height: 40,
      groupBordered: true,
      showLastDivider: false,
    );
    const b = TCellThemeData(
      titleStyle: TextStyle(fontSize: 20),
      requiredStyle: TextStyle(fontSize: 21),
      subtitleStyle: TextStyle(fontSize: 22),
      noteStyle: TextStyle(fontSize: 23),
      groupTitleStyle: TextStyle(fontSize: 24),
      arrowColor: Colors.blue,
      borderColor: Colors.red,
      groupBorderColor: Colors.black,
      backgroundColor: Colors.black,
      pressedColor: Colors.white,
      padding: EdgeInsets.all(4),
      cardBorderRadius: BorderRadius.all(Radius.circular(4)),
      cardPadding: EdgeInsets.all(5),
      titlePadding: EdgeInsets.all(6),
      showBottomBorder: false,
      height: 60,
      groupBordered: false,
      showLastDivider: true,
    );

    test('copyWith 与 lerp 覆盖全部字段', () {
      final copied = a.copyWith(height: 50);
      expect(copied.height, 50);
      expect(copied.titleStyle, a.titleStyle);
      final value = a.lerp(b, 0.5);
      expect(value.titleStyle?.fontSize, 15);
      expect(value.requiredStyle?.fontSize, 16);
      expect(value.subtitleStyle?.fontSize, 17);
      expect(value.noteStyle?.fontSize, 18);
      expect(value.groupTitleStyle?.fontSize, 19);
      expect(value.arrowColor, isNotNull);
      expect(value.borderColor, isNotNull);
      expect(value.groupBorderColor, isNotNull);
      expect(value.backgroundColor, isNotNull);
      expect(value.pressedColor, isNotNull);
      expect(value.padding, const EdgeInsets.all(3));
      expect(value.cardBorderRadius, BorderRadius.circular(3));
      expect(value.cardPadding, const EdgeInsets.all(4));
      expect(value.titlePadding, const EdgeInsets.all(5));
      expect(value.showBottomBorder, false);
      expect(value.height, 50);
      expect(value.groupBordered, false);
      expect(value.showLastDivider, true);
      expect(a.lerp(null, 0.5), same(a));
    });
  });
}

void requiredMarkerOwnershipTests() {
  for (final m3 in [false, true]) {
    testWidgets('required marker isolates ambient typography M3=$m3', (
      tester,
    ) async {
      final heights = <double>[];
      for (final hostile in [false, true]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              useMaterial3: m3,
              textTheme: TextTheme(
                bodyMedium: TextStyle(
                  fontSize: hostile ? 80 : 14,
                  letterSpacing: hostile ? 18 : 0,
                  wordSpacing: hostile ? 9 : 0,
                  shadows: hostile
                      ? const [Shadow(color: Colors.pink, blurRadius: 3)]
                      : null,
                ),
              ),
              extensions: [TThemeData.defaultData()],
            ),
            home: const Scaffold(
              body: TCell(title: Text('title'), required: true),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final style =
            (tester.renderObject<RenderParagraph>(find.text(' *')).text
                    as TextSpan)
                .style!;
        expect(style.fontSize, 14);
        expect(style.letterSpacing, 0);
        expect(style.wordSpacing, 0);
        expect(style.shadows, anyOf(isNull, isEmpty));
        heights.add(tester.getSize(find.byType(TCell)).height);
      }
      expect(heights.first, heights.last);
    });
    testWidgets('requiredStyle and caller content theme survive M3=$m3', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            useMaterial3: m3,
            textTheme: const TextTheme(
              bodyMedium: TextStyle(fontSize: 31, color: Colors.green),
            ),
            extensions: [
              TThemeData.defaultData(),
              const TCellThemeData(
                requiredStyle: TextStyle(
                  fontSize: 21,
                  color: Colors.blue,
                  letterSpacing: 3,
                  shadows: [Shadow(color: Colors.blue, blurRadius: 2)],
                ),
              ),
            ],
          ),
          home: Scaffold(
            body: TCell(
              required: true,
              title: Builder(
                builder: (context) => Text(
                  'custom',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final marker =
          (tester.renderObject<RenderParagraph>(find.text(' *')).text
                  as TextSpan)
              .style!;
      final custom =
          (tester.renderObject<RenderParagraph>(find.text('custom')).text
                  as TextSpan)
              .style!;
      expect(marker.fontSize, 21);
      expect(marker.color, Colors.blue);
      expect(marker.letterSpacing, 3);
      expect(marker.shadows!.single.color, Colors.blue);
      expect(custom.fontSize, 31);
      expect(custom.color, Colors.green);
    });
  }
}
