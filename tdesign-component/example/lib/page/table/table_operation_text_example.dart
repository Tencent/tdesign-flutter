import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'table')
class TableOperationTextExample extends StatelessWidget {
  const TableOperationTextExample({super.key});

  static final _rows = List<List<String>>.generate(
    10,
    (index) => [index == 9 ? '内容内容内容内容' : '内容', '内容', '内容'],
  );

  @override
  Widget build(BuildContext context) {
    return TTable(
      columns: [
        for (var index = 0; index < 3; index++)
          TTableColumn<List<String>>(
            id: 'title${index + 1}',
            header: const Text('标题'),
            cellBuilder: (_, row, _) => Text(row[index]),
          ),
        TTableColumn<List<String>>(
          id: 'actions',
          header: const Text('标题'),
          cellBuilder: (context, _, _) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '修改',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.tTheme.brandColor),
                ),
              ),
              Flexible(
                child: Text(
                  '通过',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.tTheme.brandColor),
                ),
              ),
            ],
          ),
        ),
      ],
      data: _rows,
    );
  }
}
