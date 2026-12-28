import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'table')
class TableSortableExample extends StatefulWidget {
  const TableSortableExample({super.key});

  @override
  State<TableSortableExample> createState() => _TableSortableExampleState();
}

class _TableSortableExampleState extends State<TableSortableExample> {
  static final _rows = List<List<String>>.generate(
    10,
    (index) => [index == 9 ? '内容内容内容内容' : '内容', '内容', '内容', '内容'],
  );

  TTableSort? _sort;

  List<TTableColumn<List<String>>> get _columns =>
      List<TTableColumn<List<String>>>.generate(
        4,
        (index) => TTableColumn<List<String>>(
          id: 'title${index + 1}',
          header: const Text('标题'),
          comparator: (first, second) => first[index].compareTo(second[index]),
          cellBuilder: (_, row, _) => Text(row[index]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return TTable(
      key: const ValueKey('table-sortable'),
      columns: _columns,
      data: _rows,
      sort: _sort,
      onSortChanged: (value) => setState(() => _sort = value),
    );
  }
}
