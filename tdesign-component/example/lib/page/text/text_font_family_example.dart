import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'text')
class TextFontFamilyExample extends StatelessWidget {
  const TextFontFamilyExample({super.key});

  Widget _buildFontFamily(BuildContext context) {
    return const TText(
      '0123456789',
      style: TextStyle(fontFamily: 'TCloudNumber', package: 'tdesign_flutter'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildFontFamily(context);
  }
}
