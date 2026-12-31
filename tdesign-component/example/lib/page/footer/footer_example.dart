import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'footer')
class FooterExample extends StatelessWidget {
  const FooterExample({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildFooter(context);
  }
}

Widget _buildFooter(BuildContext context) {
  return const TFooter(
    text: 'Copyright © 2019-2023 TDesign.All Rights Reserved.',
  );
}
