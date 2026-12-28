import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'text')
class PlainTextExample extends StatelessWidget {
  const PlainTextExample({super.key});
  Widget _buildPlainText(BuildContext context) {
    return const TText(exampleText);
  }

  static const exampleText = '文本 Text';

  @override
  Widget build(BuildContext context) {
    return _buildPlainText(context);
  }
}
