import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'progress')
class ProgressPlumpExample extends StatelessWidget {
  const ProgressPlumpExample({super.key});

  Widget _buildPlump(BuildContext context) {
    return TProgress.plump(value: 0.8);
  }

  @override
  Widget build(BuildContext context) {
    return _buildPlump(context);
  }
}
