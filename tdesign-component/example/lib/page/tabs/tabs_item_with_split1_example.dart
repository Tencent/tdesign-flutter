import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'tabs')
class TabsItemWithSplit1Example extends StatelessWidget {
  const TabsItemWithSplit1Example({super.key});

  Widget _buildItemWithSplit1(BuildContext context) {
    return const DefaultTabController(
      length: 2,
      child: TTabsBar(
        tabs: [
          TTab(text: '选项'),
          TTab(text: '选项'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildItemWithSplit1(context);
  }
}
