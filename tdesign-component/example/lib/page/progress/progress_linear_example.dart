import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'progress')
class ProgressLinearExample extends StatelessWidget {
  const ProgressLinearExample({super.key});

  Widget _buildLinear(BuildContext context) {
    return TProgress.linear(value: 0.8);
  }

  @override
  Widget build(BuildContext context) {
    return _buildLinear(context);
  }
}
