import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'timeCounter')
class TimeCounterRoundSimpleExample extends StatelessWidget {
  const TimeCounterRoundSimpleExample({super.key});

  @override
  Widget build(BuildContext context) {
    return _buildRoundSimple(context);
  }
}

Widget _buildRoundSimple(BuildContext context) {
  return const TTimeCounter(
    time: 96 * 60 * 1000,
    variant: TTimeCounterVariant.round,
  );
}
