import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'empty')
class IconEmptyExample extends StatelessWidget {
  const IconEmptyExample({super.key});

  Widget _iconEmpty(BuildContext context) {
    return const TEmpty(emptyText: '描述文字');
  }

  @override
  Widget build(BuildContext context) {
    return _iconEmpty(context);
  }
}
