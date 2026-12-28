import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'textarea')
class TextareaLabelExample extends StatelessWidget {
  const TextareaLabelExample({super.key});

  Widget _buildLabel(BuildContext context) => const SizedBox(
    height: 128,
    child: TTextarea(label: '标签文字', hintText: '请输入文字', minLines: 2),
  );

  @override
  Widget build(BuildContext context) {
    return _buildLabel(context);
  }
}
