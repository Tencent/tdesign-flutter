import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'timeCounter')
class TimeCounterUnitSimpleExample extends StatelessWidget {
  const TimeCounterUnitSimpleExample({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildUnitSimple(context);
  }
}

Widget _buildUnitSimple(BuildContext context) {
  return const TTimeCounter(
    time: 96 * 60 * 1000,
    variant: TTimeCounterVariant.round,
    splitWithUnit: true,
  );
}
