import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../helpers/text_slot_regression.dart';

void main() {
  registerNativeParagraphContractTests(
    'Table header slot',
    (child) => SizedBox(
      width: 320,
      child: TTable<int>(
        columns: [
          TTableColumn(
            id: 'value',
            header: child,
            cellBuilder: (_, _, _) => const Text('body'),
          ),
        ],
        data: const [1],
      ),
    ),
    reset: false,
  );
  registerNativeParagraphContractTests(
    'Table cell slot',
    (child) => SizedBox(
      width: 320,
      child: TTable<int>(
        columns: [
          TTableColumn(
            id: 'value',
            header: const Text('head'),
            cellBuilder: (_, _, _) => child,
          ),
        ],
        data: const [1],
      ),
    ),
    reset: false,
  );

  registerTextSlotParityTests(
    'Table header slot',
    (child) => SizedBox(
      width: 320,
      child: TTable<int>(
        columns: [
          TTableColumn(
            id: 'value',
            header: child,
            cellBuilder: (_, _, _) => const Text('body'),
          ),
        ],
        data: const [1],
      ),
    ),
  );
  registerTextSlotParityTests(
    'Table cell slot',
    (child) => SizedBox(
      width: 320,
      child: TTable<int>(
        columns: [
          TTableColumn(
            id: 'value',
            header: const Text('head'),
            cellBuilder: (_, _, _) => child,
          ),
        ],
        data: const [1],
      ),
    ),
  );

  const rows = [_Row('Alice', 30), _Row('Bob', 20), _Row('Carol', 40)];

  List<TTableColumn<_Row>> columns() => [
    TTableColumn<_Row>(
      id: 'name',
      header: const Text('Name'),
      cellBuilder: (_, row, _) => Text(row.name),
      comparator: (a, b) => a.name.compareTo(b.name),
    ),
    TTableColumn<_Row>(
      id: 'age',
      header: const Text('Age'),
      cellBuilder: (_, row, _) => Text('${row.age}'),
      comparator: (a, b) => a.age.compareTo(b.age),
      align: TTableColumnAlign.right,
    ),
  ];

  Widget app(
    Widget child, {
    TTableThemeData? tableTheme,
    ThemeData? materialTheme,
  }) {
    var theme = materialTheme ?? TThemeBuilder.light(TThemeData.defaultData());
    if (tableTheme != null) {
      theme = theme.mergeExtension(tableTheme);
    }
    return MaterialApp(
      theme: theme,
      home: Scaffold(body: SizedBox(width: 360, child: child)),
    );
  }

  group('TTable rendering', () {
    testWidgets('渲染表头和强类型单元格', (tester) async {
      await tester.pumpWidget(app(TTable(columns: columns(), data: rows)));
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('40'), findsOneWidget);
      expect(tester.getSize(find.byType(TTable<_Row>)).height, 152);
    });

    testWidgets('未指定列宽时均分有界表格宽度', (tester) async {
      await tester.pumpWidget(app(TTable(columns: columns(), data: rows)));
      final cellWidths = tester
          .widgetList<Container>(find.byType(Container))
          .map((container) => container.constraints?.maxWidth)
          .whereType<double>()
          .where((width) => width == 180)
          .length;
      expect(cellWidths, greaterThanOrEqualTo(8));
    });

    testWidgets('横向无界时按列宽总和自然展开', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: TThemeBuilder.light(TThemeData.defaultData()),
          home: Scaffold(
            body: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: TTable(columns: columns(), data: rows),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(TTable<_Row>)).width, 240);
    });

    testWidgets('横向无界选择模式包含选择列宽度', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: TThemeBuilder.light(TThemeData.defaultData()),
          home: Scaffold(
            body: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: TTable(
                columns: columns(),
                data: rows,
                selectionMode: TTableSelectionMode.multiple,
                onSelectionChanged: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(TTable<_Row>)).width, 288);
    });

    testWidgets('默认展示横向分割线', (tester) async {
      await tester.pumpWidget(app(TTable(columns: columns(), data: rows)));
      final borders = _tableBorders(tester).toList();
      expect(
        borders.any(
          (border) =>
              border.bottom.style == BorderStyle.solid &&
              border.left.style == BorderStyle.none,
        ),
        isTrue,
      );
    });

    testWidgets('showHeader=false 隐藏表头', (tester) async {
      await tester.pumpWidget(
        app(TTable(columns: columns(), data: rows, showHeader: false)),
      );
      expect(find.text('Name'), findsNothing);
      expect(find.text('Alice'), findsOneWidget);
    });

    testWidgets('loading 仅遮罩表体并保留已有数据', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: rows,
            loading: true,
            loadingWidget: const Text('Loading'),
            footer: const Text('Footer'),
            onCellTap: (_) => taps++,
          ),
        ),
      );
      expect(find.text('Loading'), findsOneWidget);
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Alice'), findsOneWidget);
      final header = tester.getRect(find.text('Name'));
      final overlay = tester.getRect(
        find.byWidgetPredicate(
          (widget) => widget is AbsorbPointer && widget.absorbing,
        ),
      );
      final footer = tester.getRect(find.text('Footer'));
      expect(overlay.top, greaterThanOrEqualTo(header.bottom));
      expect(overlay.bottom, lessThanOrEqualTo(footer.top));
      await tester.tap(find.text('Alice'), warnIfMissed: false);
      expect(taps, 0);
    });

    testWidgets('loading 默认显示 TLoading', (tester) async {
      await tester.pumpWidget(
        app(TTable(columns: columns(), data: rows, loading: true)),
      );
      expect(find.byType(TLoading), findsOneWidget);
    });

    testWidgets('空数据 loading 保留表头并提供有限表体高度', (tester) async {
      await tester.pumpWidget(
        app(TTable<_Row>(columns: columns(), data: const [], loading: true)),
      );
      final header = tester.getRect(find.text('Name'));
      final overlay = tester.getRect(
        find.byWidgetPredicate(
          (widget) => widget is AbsorbPointer && widget.absorbing,
        ),
      );
      expect(overlay.top, greaterThanOrEqualTo(header.bottom));
      expect(overlay.height, greaterThanOrEqualTo(96));
    });

    testWidgets('空数据使用 empty 槽位', (tester) async {
      await tester.pumpWidget(
        app(
          TTable<_Row>(
            columns: columns(),
            data: const [],
            empty: const Text('Empty'),
          ),
        ),
      );
      expect(find.text('Empty'), findsOneWidget);
    });

    testWidgets('空数据默认使用本地化 TEmpty', (tester) async {
      await tester.pumpWidget(
        app(TTable<_Row>(columns: columns(), data: const [])),
      );
      expect(find.byType(TEmpty), findsOneWidget);
      expect(find.text('暂无数据'), findsOneWidget);
    });

    testWidgets('footer 渲染在表格底部', (tester) async {
      await tester.pumpWidget(
        app(
          TTable(columns: columns(), data: rows, footer: const Text('Footer')),
        ),
      );
      expect(find.text('Footer'), findsOneWidget);
    });

    testWidgets('左中右固定列按分区渲染', (tester) async {
      final fixedColumns = [
        TTableColumn<_Row>(
          id: 'left',
          header: const Text('Left'),
          fixed: TTableColumnFixed.left,
          width: 60,
          cellBuilder: (_, row, _) => Text('L-${row.name}'),
        ),
        TTableColumn<_Row>(
          id: 'center',
          header: const Text('Center'),
          width: 200,
          cellBuilder: (_, row, _) => Text('C-${row.name}'),
        ),
        TTableColumn<_Row>(
          id: 'right',
          header: const Text('Right'),
          fixed: TTableColumnFixed.right,
          width: 60,
          cellBuilder: (_, row, _) => Text('R-${row.name}'),
        ),
      ];
      await tester.pumpWidget(app(TTable(columns: fixedColumns, data: rows)));
      expect(find.text('Left'), findsOneWidget);
      expect(find.text('Center'), findsOneWidget);
      expect(find.text('Right'), findsOneWidget);
    });

    testWidgets('表头与表体中间列共享横向滚动偏移', (tester) async {
      final fixedColumns = [
        TTableColumn<_Row>(
          id: 'left',
          header: const Text('Left'),
          fixed: TTableColumnFixed.left,
          width: 60,
          cellBuilder: (_, row, _) => Text('L-${row.name}'),
        ),
        TTableColumn<_Row>(
          id: 'first',
          header: const Text('Center A'),
          width: 160,
          cellBuilder: (_, row, _) => Text('A-${row.name}'),
        ),
        TTableColumn<_Row>(
          id: 'second',
          header: const Text('Center B'),
          width: 160,
          cellBuilder: (_, row, _) => Text('B-${row.name}'),
        ),
        TTableColumn<_Row>(
          id: 'right',
          header: const Text('Right'),
          fixed: TTableColumnFixed.right,
          width: 60,
          cellBuilder: (_, row, _) => Text('R-${row.name}'),
        ),
      ];
      await tester.pumpWidget(app(TTable(columns: fixedColumns, data: rows)));
      final headerStart = tester.getTopLeft(find.text('Center A')).dx;
      final rowStart = tester.getTopLeft(find.text('A-Alice')).dx;
      final fixedStart = tester.getTopLeft(find.text('Left')).dx;
      await tester.drag(find.text('Center A'), const Offset(-80, 0));
      await tester.pump();
      expect(
        tester.getTopLeft(find.text('Center A')).dx - headerStart,
        lessThan(0),
      );
      expect(
        tester.getTopLeft(find.text('A-Alice')).dx - rowStart,
        tester.getTopLeft(find.text('Center A')).dx - headerStart,
      );
      expect(tester.getTopLeft(find.text('Left')).dx, fixedStart);
    });

    testWidgets('三种对齐方式进入单元格布局', (tester) async {
      final alignColumns = [
        for (final align in TTableColumnAlign.values)
          TTableColumn<_Row>(
            id: align.name,
            header: Text(align.name),
            align: align,
            cellBuilder: (_, _, _) => Text('cell-${align.name}'),
          ),
      ];
      await tester.pumpWidget(app(TTable(columns: alignColumns, data: rows)));
      expect(find.text('cell-left'), findsNWidgets(3));
      expect(find.text('cell-center'), findsNWidgets(3));
      expect(find.text('cell-right'), findsNWidgets(3));
    });

    testWidgets('数据缩减后共享横向滚动保持可用', (tester) async {
      var visibleRows = List.generate(8, (index) => _Row('R$index', index));
      late StateSetter update;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return TTable(columns: columns(), data: visibleRows);
            },
          ),
        ),
      );
      update(() => visibleRows = visibleRows.take(2).toList());
      await tester.pump();
      await tester.pump();
      expect(find.text('R7'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('controlled sorting', () {
    testWidgets('sort 对副本排序且不修改输入列表', (tester) async {
      final input = List<_Row>.of(rows);
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: input,
            sort: const TTableSort(
              columnId: 'age',
              direction: TTableSortDirection.ascending,
            ),
          ),
        ),
      );
      final texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data)
          .whereType<String>()
          .toList();
      expect(texts.indexOf('Bob'), lessThan(texts.indexOf('Alice')));
      expect(input, rows);
    });

    testWidgets('降序排序反转比较器', (tester) async {
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: rows,
            sort: const TTableSort(
              columnId: 'age',
              direction: TTableSortDirection.descending,
            ),
          ),
        ),
      );
      final texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data)
          .whereType<String>()
          .toList();
      expect(texts.indexOf('Carol'), lessThan(texts.indexOf('Alice')));
    });

    testWidgets('点击排序列按升序、降序、未排序请求状态', (tester) async {
      TTableSort? requested;
      Future<void> pump(TTableSort? sort) => tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: rows,
            sort: sort,
            onSortChanged: (value) => requested = value,
          ),
        ),
      );

      await pump(null);
      await tester.tap(find.text('Age'));
      expect(
        requested,
        const TTableSort(
          columnId: 'age',
          direction: TTableSortDirection.ascending,
        ),
      );

      await pump(requested);
      await tester.tap(find.text('Age'));
      expect(
        requested,
        const TTableSort(
          columnId: 'age',
          direction: TTableSortDirection.descending,
        ),
      );

      await pump(requested);
      await tester.tap(find.text('Age'));
      expect(requested, isNull);

      await pump(null);
      await tester.tap(find.text('Name'));
      expect(requested?.columnId, 'name');
      expect(requested?.direction, TTableSortDirection.ascending);
    });

    testWidgets('未知或无 comparator 的 sort 保持原顺序', (tester) async {
      final plainColumns = [
        TTableColumn<_Row>(
          id: 'name',
          header: const Text('Name'),
          cellBuilder: (_, row, _) => Text(row.name),
        ),
      ];
      await tester.pumpWidget(
        app(
          TTable(
            columns: plainColumns,
            data: rows,
            sort: const TTableSort(
              columnId: 'unknown',
              direction: TTableSortDirection.ascending,
            ),
          ),
        ),
      );
      expect(find.text('Alice'), findsOneWidget);
    });

    test('TTableSort 支持值相等', () {
      const a = TTableSort(
        columnId: 'age',
        direction: TTableSortDirection.ascending,
      );
      const b = TTableSort(
        columnId: 'age',
        direction: TTableSortDirection.ascending,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(
        a,
        isNot(
          const TTableSort(
            columnId: 'name',
            direction: TTableSortDirection.ascending,
          ),
        ),
      );
    });
  });

  group('controlled selection', () {
    testWidgets('行选择请求新 Set 且不修改输入 Set', (tester) async {
      const selected = <_Row>{};
      Set<_Row>? requested;
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: rows,
            selectionMode: TTableSelectionMode.multiple,
            selectedRows: selected,
            onSelectionChanged: (value) => requested = value,
          ),
        ),
      );
      await tester.tap(find.byType(TCheckbox).at(1));
      expect(requested, contains(rows.first));
      expect(selected, isEmpty);
    });

    testWidgets('已选中行点击后请求移除', (tester) async {
      Set<_Row>? requested;
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: rows,
            selectionMode: TTableSelectionMode.multiple,
            selectedRows: {rows.first},
            onSelectionChanged: (value) => requested = value,
          ),
        ),
      );
      await tester.tap(find.byType(TCheckbox).at(1));
      expect(requested, isNot(contains(rows.first)));
    });

    testWidgets('rowKey 在数据对象重建后保持受控选中状态', (tester) async {
      const previousAlice = _Row('Alice', 29);
      Set<_Row>? requested;
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: rows,
            rowKey: (row) => row.name,
            selectionMode: TTableSelectionMode.multiple,
            selectedRows: const {previousAlice},
            onSelectionChanged: (value) => requested = value,
          ),
        ),
      );

      expect(
        tester.widget<TCheckbox>(find.byType(TCheckbox).at(1)).value,
        true,
      );
      await tester.tap(find.byType(TCheckbox).at(1));
      expect(requested, isEmpty);
    });

    testWidgets('rowKey 拒绝当前数据中的重复标识', (tester) async {
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: const [_Row('Alice', 20), _Row('Alice', 30)],
            rowKey: (row) => row.name,
          ),
        ),
      );

      expect(tester.takeException(), isFlutterError);
    });

    testWidgets('rowKey 在数据换序后保持有状态单元格归属于业务行', (tester) async {
      var visibleRows = const [_Row('Alice', 30), _Row('Bob', 20)];
      late StateSetter update;
      final statefulColumns = [
        TTableColumn<_Row>(
          id: 'name',
          header: const Text('Name'),
          cellBuilder: (_, row, _) => _StatefulCell(label: row.name),
        ),
      ];
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return TTable(
                columns: statefulColumns,
                data: visibleRows,
                rowKey: (row) => row.name,
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Alice: 0'));
      await tester.pump();
      expect(find.text('Alice: 1'), findsOneWidget);
      update(() => visibleRows = visibleRows.reversed.toList());
      await tester.pump();

      expect(find.text('Alice: 1'), findsOneWidget);
      expect(find.text('Bob: 0'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Bob: 0')).dy,
        lessThan(tester.getTopLeft(find.text('Alice: 1')).dy),
      );
    });

    testWidgets('未提供 rowKey 时允许重复的同一行对象', (tester) async {
      const repeated = _Row('Repeated', 1);
      await tester.pumpWidget(
        app(TTable(columns: columns(), data: const [repeated, repeated])),
      );

      expect(find.text('Repeated'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('rowKey 选择新行时保留当前数据外的受控选中项', (tester) async {
      const selectedOutsideData = _Row('Bob', 18);
      const currentAlice = _Row('Alice', 30);
      Set<_Row>? requested;
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: const [currentAlice],
            rowKey: (row) => row.name,
            selectionMode: TTableSelectionMode.multiple,
            selectedRows: const {selectedOutsideData},
            onSelectionChanged: (value) => requested = value,
          ),
        ),
      );

      await tester.tap(find.byType(TCheckbox).at(1));
      expect(requested, hasLength(2));
      expect(requested, contains(same(selectedOutsideData)));
      expect(requested, contains(same(currentAlice)));
    });

    testWidgets('表头全选只包含可选行', (tester) async {
      Set<_Row>? requested;
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: rows,
            selectionMode: TTableSelectionMode.multiple,
            rowSelectable: (_, index) => index != 1,
            onSelectionChanged: (value) => requested = value,
          ),
        ),
      );
      await tester.tap(find.byType(TCheckbox).first);
      expect(requested, {rows[0], rows[2]});
    });

    testWidgets('部分选中时表头显示 tristate 并可清空', (tester) async {
      Set<_Row>? requested;
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: rows,
            selectionMode: TTableSelectionMode.multiple,
            selectedRows: {rows.first},
            onSelectionChanged: (value) => requested = value,
          ),
        ),
      );
      final selectAll = tester.widget<TCheckbox>(find.byType(TCheckbox).first);
      expect(selectAll.value, isNull);
      await tester.tap(find.byType(TCheckbox).first);
      expect(requested, isEmpty);
    });

    testWidgets('不可选行 Checkbox 禁用', (tester) async {
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: rows,
            selectionMode: TTableSelectionMode.multiple,
            rowSelectable: (_, index) => index != 0,
            onSelectionChanged: (_) {},
          ),
        ),
      );
      expect(
        tester.widget<TCheckbox>(find.byType(TCheckbox).at(1)).onChanged,
        isNull,
      );
    });

    testWidgets('空数据时全选 Checkbox 禁用', (tester) async {
      await tester.pumpWidget(
        app(
          TTable<_Row>(
            columns: columns(),
            data: const [],
            selectionMode: TTableSelectionMode.multiple,
            onSelectionChanged: (_) {},
          ),
        ),
      );
      expect(
        tester.widget<TCheckbox>(find.byType(TCheckbox)).onChanged,
        isNull,
      );
    });

    testWidgets('选择框隔离页面级 CheckboxTheme 样式污染', (tester) async {
      final pollutedTheme = TThemeBuilder.light(TThemeData.defaultData())
          .copyWith(
            checkboxTheme: const CheckboxThemeData(
              fillColor: WidgetStatePropertyAll(Colors.purple),
              checkColor: WidgetStatePropertyAll(Colors.orange),
              shape: CircleBorder(),
              side: BorderSide(color: Colors.red, width: 4),
            ),
          );

      Set<_Row>? selection;
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: rows,
            selectionMode: TTableSelectionMode.multiple,
            onSelectionChanged: (value) => selection = value,
          ),
          materialTheme: pollutedTheme,
        ),
      );

      final checkboxes = find.byType(TCheckbox);
      expect(checkboxes, findsNWidgets(4));
      expect(tester.getSize(checkboxes.first).width, 48);
      final indicator = find.byIcon(TIcons.circle).first;
      expect(tester.getSize(indicator), const Size.square(20));
      expect(
        tester.widget<Icon>(indicator).color,
        TThemeData.defaultData().componentBorder,
      );
      await tester.tap(checkboxes.first);
      expect(selection, rows.toSet());
    });
  });

  group('callbacks and theme', () {
    testWidgets('点击单元格返回强类型行列上下文', (tester) async {
      _Row? tappedRow;
      String? tappedColumn;
      int? tappedRowIndex;
      int? tappedColumnIndex;
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: rows,
            onCellTap: (cell) {
              tappedRow = cell.row;
              tappedColumn = cell.column.id;
              tappedColumnIndex = cell.columnIndex;
            },
            onRowTap: (index, _) => tappedRowIndex = index,
          ),
        ),
      );
      await tester.tap(find.text('Alice'));
      expect(tappedRow, rows.first);
      expect(tappedColumn, 'name');
      expect(tappedRowIndex, 0);
      expect(tappedColumnIndex, 0);
    });

    testWidgets('cell 上下文返回排序后行索引和原始固定列索引', (tester) async {
      TTableCellContext<_Row>? tapped;
      final contextColumns = [
        TTableColumn<_Row>(
          id: 'left',
          header: const Text('Left'),
          fixed: TTableColumnFixed.left,
          width: 60,
          cellBuilder: (_, row, _) => Text('L-${row.name}'),
        ),
        TTableColumn<_Row>(
          id: 'age',
          header: const Text('Age'),
          comparator: (a, b) => a.age.compareTo(b.age),
          cellBuilder: (_, row, _) => Text('A-${row.name}'),
        ),
        TTableColumn<_Row>(
          id: 'right',
          header: const Text('Right'),
          fixed: TTableColumnFixed.right,
          width: 60,
          cellBuilder: (_, row, _) => Text('R-${row.name}'),
        ),
      ];
      await tester.pumpWidget(
        app(
          TTable(
            columns: contextColumns,
            data: rows,
            sort: const TTableSort(
              columnId: 'age',
              direction: TTableSortDirection.ascending,
            ),
            onCellTap: (cell) => tapped = cell,
          ),
        ),
      );

      await tester.tap(find.text('R-Bob'));
      expect(tapped?.row, rows[1]);
      expect(tapped?.rowIndex, 0);
      expect(tapped?.column.id, 'right');
      expect(tapped?.columnIndex, 2);
    });

    testWidgets('maxHeight 仅约束表体并产生垂直滚动通知', (tester) async {
      var notifications = 0;
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: List.generate(20, (index) => _Row('R$index', index)),
            maxHeight: 160,
            onScroll: (_) => notifications++,
          ),
        ),
      );
      await tester.drag(_verticalScrollView(), const Offset(0, -200));
      await tester.pump();
      expect(notifications, greaterThan(0));
    });

    testWidgets('表头与表体紧邻且 maxHeight 不影响表头', (tester) async {
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: List.generate(20, (index) => _Row('R$index', index)),
            maxHeight: 120,
          ),
        ),
      );
      final header = tester.getRect(find.text('Name'));
      final body = tester.getRect(_verticalScrollView());
      expect(body.top, greaterThanOrEqualTo(header.bottom));
      expect(body.height, lessThanOrEqualTo(120));
    });

    testWidgets('height 固定整个表格并让剩余表体滚动', (tester) async {
      var notifications = 0;
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: List.generate(20, (index) => _Row('R$index', index)),
            height: 240,
            footer: const SizedBox(height: 24, child: Text('Footer')),
            onScroll: (_) => notifications++,
          ),
        ),
      );

      expect(tester.getSize(find.byType(TTable<_Row>)).height, 240);
      final header = tester.getRect(find.text('Name'));
      final body = tester.getRect(_verticalScrollView());
      final footer = tester.getRect(find.text('Footer'));
      expect(body.top, greaterThanOrEqualTo(header.bottom));
      expect(body.bottom, lessThanOrEqualTo(footer.top));
      await tester.drag(_verticalScrollView(), const Offset(0, -200));
      await tester.pump();
      expect(notifications, greaterThan(0));
    });

    testWidgets('height 在空数据且隐藏表头时仍为 empty 和 footer 分配空间', (tester) async {
      await tester.pumpWidget(
        app(
          TTable<_Row>(
            columns: columns(),
            data: const [],
            height: 180,
            showHeader: false,
            empty: const Text('No rows'),
            footer: const SizedBox(height: 24, child: Text('Footer')),
          ),
        ),
      );

      final table = tester.getRect(find.byType(TTable<_Row>));
      final empty = tester.getRect(find.text('No rows'));
      final footer = tester.getRect(find.text('Footer'));
      expect(table.height, 180);
      expect(find.text('Name'), findsNothing);
      expect(empty.top, greaterThanOrEqualTo(table.top));
      expect(empty.bottom, lessThanOrEqualTo(footer.top));
      expect(footer.bottom, lessThanOrEqualTo(table.bottom));
    });

    testWidgets('minWidth 约束自动列和显式列宽', (tester) async {
      final widthColumns = [
        TTableColumn<_Row>(
          id: 'name',
          header: const Text('Wide name'),
          minWidth: 240,
          cellBuilder: (_, row, _) => Text(row.name),
        ),
        TTableColumn<_Row>(
          id: 'age',
          header: const Text('Wide age'),
          minWidth: 160,
          cellBuilder: (_, row, _) => Text('${row.age}'),
        ),
        TTableColumn<_Row>(
          id: 'score',
          header: const Text('Wide score'),
          width: 40,
          minWidth: 80,
          cellBuilder: (_, row, _) => Text('${row.age}'),
        ),
      ];
      await tester.pumpWidget(app(TTable(columns: widthColumns, data: rows)));

      final widths = tester
          .widgetList<Container>(find.byType(Container))
          .map((container) => container.constraints?.maxWidth)
          .whereType<double>()
          .toList();
      expect(widths, contains(240));
      expect(widths, contains(160));
      expect(widths, contains(80));
      final horizontalScrollViews = find.byWidgetPredicate(
        (widget) =>
            widget is SingleChildScrollView &&
            widget.scrollDirection == Axis.horizontal,
      );
      expect(horizontalScrollViews, findsNWidgets(2));
      for (final element in horizontalScrollViews.evaluate()) {
        final scrollable = find.descendant(
          of: find.byWidget(element.widget),
          matching: find.byType(Scrollable),
        );
        expect(
          tester.state<ScrollableState>(scrollable).position.maxScrollExtent,
          greaterThan(0),
        );
      }
    });

    testWidgets('cellSpanBuilder 合并行列且覆盖坐标不再构建', (tester) async {
      final built = <String>[];
      TTableCellContext<_Row>? tapped;
      var tapCount = 0;
      final mergedColumns = List.generate(
        3,
        (columnIndex) => TTableColumn<_Row>(
          id: 'column-$columnIndex',
          header: Text('Column $columnIndex'),
          width: 100,
          cellBuilder: (_, _, rowIndex) {
            final value = '$rowIndex-$columnIndex';
            built.add(value);
            return Text(value);
          },
        ),
      );
      await tester.pumpWidget(
        app(
          TTable(
            columns: mergedColumns,
            data: rows,
            cellSpanBuilder: (cell) =>
                cell.rowIndex == 0 && cell.columnIndex == 0
                ? const TTableCellSpan(rowSpan: 2, columnSpan: 2)
                : null,
            onCellTap: (cell) {
              tapCount++;
              tapped = cell;
            },
          ),
        ),
      );

      expect(built, isNot(contains('0-1')));
      expect(built, isNot(contains('1-0')));
      expect(built, isNot(contains('1-1')));
      final mergedCell = find
          .ancestor(of: find.text('0-0'), matching: find.byType(Container))
          .first;
      expect(tester.getSize(mergedCell), const Size(200, 76));
      await tester.tap(find.text('0-0'));
      expect(tapped?.rowIndex, 0);
      expect(tapped?.columnIndex, 0);
      tapCount = 0;
      tapped = null;
      final mergedRect = tester.getRect(mergedCell);
      await tester.tapAt(mergedRect.bottomRight - const Offset(20, 10));
      expect(tapCount, 1);
      expect(tapped?.rowIndex, 0);
      expect(tapped?.columnIndex, 0);
    });

    testWidgets('cellSpanBuilder 拒绝越界和跨固定区域', (tester) async {
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: rows,
            cellSpanBuilder: (_) =>
                const TTableCellSpan(rowSpan: 4, columnSpan: 1),
          ),
        ),
      );
      expect(tester.takeException(), isFlutterError);

      final fixedColumns = [
        TTableColumn<_Row>(
          id: 'left',
          header: const Text('Left'),
          fixed: TTableColumnFixed.left,
          cellBuilder: (_, row, _) => Text(row.name),
        ),
        TTableColumn<_Row>(
          id: 'center',
          header: const Text('Center'),
          cellBuilder: (_, row, _) => Text('${row.age}'),
        ),
      ];
      await tester.pumpWidget(
        app(
          TTable(
            columns: fixedColumns,
            data: rows,
            cellSpanBuilder: (cell) =>
                cell.rowIndex == 0 && cell.columnIndex == 0
                ? const TTableCellSpan(columnSpan: 2)
                : null,
          ),
        ),
      );
      expect(tester.takeException(), isFlutterError);
    });

    testWidgets('cellSpanBuilder 拒绝重叠区域和横向越界', (tester) async {
      final spanColumns = List.generate(
        3,
        (index) => TTableColumn<_Row>(
          id: 'column-$index',
          header: Text('Column $index'),
          cellBuilder: (_, row, _) => Text('${row.name}-$index'),
        ),
      );
      await tester.pumpWidget(
        app(
          TTable(
            columns: spanColumns,
            data: rows,
            cellSpanBuilder: (cell) {
              if (cell.rowIndex == 0 && cell.columnIndex == 1) {
                return const TTableCellSpan(rowSpan: 2);
              }
              if (cell.rowIndex == 1 && cell.columnIndex == 0) {
                return const TTableCellSpan(columnSpan: 2);
              }
              return null;
            },
          ),
        ),
      );
      expect(tester.takeException(), isFlutterError);

      await tester.pumpWidget(
        app(
          TTable(
            columns: spanColumns,
            data: rows,
            cellSpanBuilder: (cell) =>
                cell.rowIndex == 0 && cell.columnIndex == 2
                ? const TTableCellSpan(columnSpan: 2)
                : null,
          ),
        ),
      );
      expect(tester.takeException(), isFlutterError);
    });

    testWidgets('cellSpanBuilder 在运行时拒绝非法 span 实现', (tester) async {
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: rows,
            cellSpanBuilder: (_) => const _InvalidTableCellSpan(),
          ),
        ),
      );

      expect(tester.takeException(), isFlutterError);
    });

    testWidgets('表体不继承 MediaQuery 顶部安全区留白', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: TThemeBuilder.light(TThemeData.defaultData()),
          home: Scaffold(
            body: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(padding: const EdgeInsets.only(top: 80)),
                child: SizedBox(
                  width: 360,
                  child: TTable(columns: columns(), data: rows),
                ),
              ),
            ),
          ),
        ),
      );
      final header = tester.getRect(find.text('Name'));
      final firstCell = tester.getRect(find.text('Alice'));
      expect(firstCell.top - header.bottom, lessThan(40));
    });

    testWidgets('无 maxHeight 时可放入外层滚动容器', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: TThemeBuilder.light(TThemeData.defaultData()),
          home: Scaffold(
            body: SingleChildScrollView(
              child: TTable(columns: columns(), data: rows),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('实例选择边框和斑马纹，Theme 控制尺寸和颜色', (tester) async {
      await tester.pumpWidget(
        app(
          TTable(columns: columns(), data: rows, bordered: true, stripe: true),
          tableTheme: const TTableThemeData(
            rowHeight: 52,
            headerHeight: 44,
            width: 340,
            backgroundColor: Colors.white,
            headerColor: Colors.red,
            stripeColor: Colors.green,
            borderColor: Colors.blue,
            cellPadding: EdgeInsets.all(4),
          ),
        ),
      );
      expect(find.byType(TTable<_Row>), findsOneWidget);
      expect(
        _tableBorders(
          tester,
        ).any((border) => border.left.style == BorderStyle.solid),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('未选择边框和斑马纹时保持默认关闭', (tester) async {
      await tester.pumpWidget(
        app(
          TTable(
            columns: columns(),
            data: rows,
            bordered: false,
            stripe: false,
          ),
        ),
      );
      expect(
        _tableBorders(
          tester,
        ).every((border) => border.left.style == BorderStyle.none),
        isTrue,
      );
    });
  });

  group('TTableThemeData', () {
    const a = TTableThemeData(
      rowHeight: 40,
      headerHeight: 44,
      width: 300,
      backgroundColor: Colors.white,
      headerColor: Colors.red,
      stripeColor: Colors.green,
      borderColor: Colors.black,
      cellPadding: EdgeInsets.all(4),
    );
    const b = TTableThemeData(
      rowHeight: 60,
      headerHeight: 64,
      width: 500,
      backgroundColor: Colors.black,
      headerColor: Colors.blue,
      stripeColor: Colors.yellow,
      borderColor: Colors.white,
      cellPadding: EdgeInsets.all(8),
    );

    test('copyWith 覆盖并保留全部字段', () {
      final value = a.copyWith(rowHeight: 48);
      expect(value.rowHeight, 48);
      expect(value.headerHeight, a.headerHeight);
      expect(value.width, a.width);
      expect(value.backgroundColor, a.backgroundColor);
      expect(value.headerColor, a.headerColor);
      expect(value.stripeColor, a.stripeColor);
      expect(value.borderColor, a.borderColor);
      expect(value.cellPadding, a.cellPadding);
      final all = a.copyWith(
        headerHeight: 50,
        width: 350,
        backgroundColor: Colors.red,
        headerColor: Colors.green,
        stripeColor: Colors.blue,
        borderColor: Colors.yellow,
        cellPadding: const EdgeInsets.all(9),
      );
      expect(all.headerHeight, 50);
      expect(all.width, 350);
      expect(all.backgroundColor, Colors.red);
      expect(all.headerColor, Colors.green);
      expect(all.stripeColor, Colors.blue);
      expect(all.borderColor, Colors.yellow);
      expect(all.cellPadding, const EdgeInsets.all(9));
    });

    test('lerp 插值全部视觉字段', () {
      final value = a.lerp(b, 0.5);
      expect(value.rowHeight, 50);
      expect(value.headerHeight, 54);
      expect(value.width, 400);
      expect(value.backgroundColor, isNotNull);
      expect(value.headerColor, isNotNull);
      expect(value.stripeColor, isNotNull);
      expect(value.borderColor, isNotNull);
      expect(value.cellPadding, const EdgeInsets.all(6));
      expect(a.lerp(null, 0.5), same(a));
    });
  });

  group('contracts', () {
    test('拒绝空列、无效列宽和无回调选择模式', () {
      expect(
        () => TTable<_Row>(columns: const [], data: rows),
        throwsAssertionError,
      );
      expect(
        () => TTableColumn<_Row>(
          id: 'bad',
          header: const Text('Bad'),
          width: 0,
          cellBuilder: (_, _, _) => const Text('bad'),
        ),
        throwsAssertionError,
      );
      expect(
        () => TTable(
          columns: columns(),
          data: rows,
          selectionMode: TTableSelectionMode.multiple,
        ),
        throwsAssertionError,
      );
      expect(
        () => TTable(columns: columns(), data: rows, maxHeight: 0),
        throwsAssertionError,
      );
      expect(
        () => TTable(columns: columns(), data: rows, height: 0),
        throwsAssertionError,
      );
      expect(
        () =>
            TTable(columns: columns(), data: rows, height: 200, maxHeight: 160),
        throwsAssertionError,
      );
      expect(
        () => TTableColumn<_Row>(
          id: 'bad-min',
          header: const Text('Bad'),
          minWidth: 0,
          cellBuilder: (_, _, _) => const Text('bad'),
        ),
        throwsAssertionError,
      );
      expect(() => TTableCellSpan(rowSpan: 0), throwsAssertionError);
      expect(() => TTableCellSpan(columnSpan: 0), throwsAssertionError);
    });
  });
}

Finder _verticalScrollView() => find.byWidgetPredicate(
  (widget) =>
      widget is SingleChildScrollView &&
      widget.scrollDirection == Axis.vertical,
);

Iterable<Border> _tableBorders(WidgetTester tester) sync* {
  for (final container in tester.widgetList<Container>(
    find.byType(Container),
  )) {
    final decoration = container.decoration;
    if (decoration is BoxDecoration && decoration.border is Border) {
      yield decoration.border! as Border;
    }
  }
}

class _Row {
  const _Row(this.name, this.age);

  final String name;
  final int age;
}

class _StatefulCell extends StatefulWidget {
  const _StatefulCell({required this.label});

  final String label;

  @override
  State<_StatefulCell> createState() => _StatefulCellState();
}

class _StatefulCellState extends State<_StatefulCell> {
  var count = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => count++),
      child: Text('${widget.label}: $count'),
    );
  }
}

class _InvalidTableCellSpan extends TTableCellSpan {
  const _InvalidTableCellSpan();

  @override
  int get rowSpan => 0;
}
