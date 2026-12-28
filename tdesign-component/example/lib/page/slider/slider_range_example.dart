import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'slider')
class SliderRangeExample extends StatefulWidget {
  const SliderRangeExample({super.key});

  @override
  State<SliderRangeExample> createState() => _SliderRangeExampleState();
}

class _SliderRangeExampleState extends State<SliderRangeExample> {
  Widget _buildRange(BuildContext context) => ColoredBox(
    color: context.tTheme.bgColorContainer,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: TRangeSlider(
        key: const ValueKey('slider-range'),
        value: _range,
        min: 0,
        max: 100,
        onChanged: (value) => setState(() => _range = value),
      ),
    ),
  );

  RangeValues _range = const RangeValues(40, 60);

  @override
  Widget build(BuildContext context) {
    return _buildRange(context);
  }
}
