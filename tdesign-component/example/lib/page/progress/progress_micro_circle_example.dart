import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'progress')
class ProgressMicroCircleExample extends StatelessWidget {
  const ProgressMicroCircleExample({super.key});

  Widget _buildMicroCircle(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TProgress.microCircular(value: 0.75),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildMicroCircle(context);
  }
}
