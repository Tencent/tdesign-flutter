import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../annotation/example_code.dart';

@ExampleCode(group: 'divider')
class DividerBaseExample extends StatelessWidget {
  const DividerBaseExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TDivider(),
          _sectionTitle(context, '带文字水平分割线'),
          const TDivider(align: TDividerAlign.left, child: Text('文字信息')),
          const TDivider(child: Text('文字信息')),
          const TDivider(align: TDividerAlign.right, child: Text('文字信息')),
          _sectionTitle(context, '垂直分割线'),
          const Padding(
            padding: EdgeInsetsDirectional.only(start: 16),
            child: Row(
              children: [
                Text('文字信息'),
                TDivider(layout: TDividerLayout.vertical),
                Text('文字信息'),
                TDivider(layout: TDividerLayout.vertical),
                Text('文字信息'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: context.tTheme.fontBodyMedium?.size,
          height: 20 / 14,
          fontWeight: context.tTheme.fontBodyMedium?.fontWeight,
          color: context.tTheme.textColorSecondary,
        ),
      ),
    );
  }
}
