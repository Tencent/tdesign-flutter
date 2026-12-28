import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'text')
class TextTokenStyleExample extends StatelessWidget {
  const TextTokenStyleExample({super.key});
  Widget _buildTokenStyle(BuildContext context) {
    return TText(
      exampleText,
      font: context.tTheme.fontHeadlineSmall,
      style: TextStyle(color: context.tTheme.brandColor),
    );
  }

  static const exampleText = '文本 Text';

  @override
  Widget build(BuildContext context) {
    return _buildTokenStyle(context);
  }
}
