import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../annotation/example_code.dart';

@ExampleCode(group: 'slider')
class SliderLabeledRangeExample extends StatefulWidget {
  const SliderLabeledRangeExample({super.key});

  @override
  State<SliderLabeledRangeExample> createState() =>
      _SliderLabeledRangeExampleState();
}

class _SliderLabeledRangeExampleState extends State<SliderLabeledRangeExample> {
  RangeValues _value = const RangeValues(40, 60);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.tTheme.bgColorContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        child: Row(
          children: [
            const TText('0'),
            Expanded(
              child: TRangeSlider(
                key: const ValueKey('slider-labeled-range'),
                value: _value,
                min: 0,
                max: 100,
                showThumbValue: true,
                thumbFormatter: _integer,
                onChanged: (value) => setState(() => _value = value),
              ),
            ),
            const TText('100'),
          ],
        ),
      ),
    );
  }

  static String _integer(double value) => value.round().toString();
}
