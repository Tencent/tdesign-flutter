// 示例的纵向刻度需要与滑块共享轨道几何。
// ignore_for_file: implementation_imports
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/src/components/slider/t_slider_geometry.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'slider')
class SliderVerticalExample extends StatefulWidget {
  const SliderVerticalExample({
    super.key,
    this.type = SliderVerticalExampleType.single,
  });

  final SliderVerticalExampleType type;

  @override
  State<SliderVerticalExample> createState() => _SliderVerticalExampleState();
}

class _SliderVerticalExampleState extends State<SliderVerticalExample> {
  /// 旋转后轨道的长度。
  static const double _trackLength = 200;

  /// 旋转后滑块自身的厚度，容纳 24px 半径的按压态光晕。
  static const double _thumbZoneWidth = SliderGeometry.hitRadius * 2;

  /// 数值与刻度文字所在的列宽。
  static const double _labelWidth = 42;

  Widget _buildVertical(BuildContext context) {
    Widget verticalSlider({
      required Widget slider,
      bool capsule = false,
      String? thumbLabel,
      double? normalizedValue,
      bool showMarks = false,
      Key? labelKey,
      Key? marksKey,
      double extraSpace = 2,
    }) {
      return SliderGeometryScope(
        axis: Axis.vertical,
        child: Builder(
          builder: (context) {
            final metrics = SliderGeometry.resolve(
              context,
              capsule: capsule,
            ).forTrackLength(_trackLength, crossExtent: _thumbZoneWidth);

            final marks = <Widget>[
              if (showMarks)
                for (var index = 0; index < 6; index++)
                  Positioned(
                    top: metrics.thumbOffset(index / 5),
                    child: FractionalTranslation(
                      translation: const Offset(0, -0.5),
                      child: TText('${index * 20}'),
                    ),
                  ),
              if (thumbLabel != null && normalizedValue != null)
                Positioned(
                  top: metrics.thumbOffset(normalizedValue),
                  child: FractionalTranslation(
                    translation: const Offset(0, -0.5),
                    child: TText(thumbLabel, key: labelKey),
                  ),
                ),
            ];

            return SizedBox(
              height: metrics.width + extraSpace,
              child: Center(
                child: SizedBox(
                  height: metrics.width,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: _thumbZoneWidth,
                        height: metrics.width,
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: RotatedBox(quarterTurns: 1, child: slider),
                        ),
                      ),
                      if (marks.isNotEmpty)
                        SizedBox(
                          key: marksKey,
                          width: _labelWidth,
                          height: metrics.width,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: marks,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    // 标题由页面 ExampleItem 的 desc 统一提供，这里只负责滑块本身。
    return switch (widget.type) {
      SliderVerticalExampleType.single => verticalSlider(
        slider: TSlider(
          key: const ValueKey('slider-vertical'),
          value: _vertical,
          min: 0,
          max: 100,
          onChanged: (value) => setState(() => _vertical = value),
        ),
        thumbLabel: _integer(_vertical),
        normalizedValue: _vertical / 100,
        labelKey: const ValueKey('slider-vertical-label'),
      ),
      SliderVerticalExampleType.scaleRange => verticalSlider(
        slider: TRangeSlider(
          key: const ValueKey('slider-vertical-scale-range'),
          value: _verticalScaleRange,
          min: 0,
          max: 100,
          divisions: 5,
          onChanged: (value) => setState(() => _verticalScaleRange = value),
        ),
        showMarks: true,
        marksKey: const ValueKey('slider-vertical-scale-labels'),
      ),
      SliderVerticalExampleType.capsule => verticalSlider(
        slider: TSlider(
          key: const ValueKey('slider-vertical-capsule'),
          value: _verticalCapsule,
          min: 0,
          max: 100,
          variant: TSliderVariant.capsule,
          onChanged: (value) => setState(() => _verticalCapsule = value),
        ),
        capsule: true,
        thumbLabel: _integer(_verticalCapsule),
        normalizedValue: _verticalCapsule / 100,
        labelKey: const ValueKey('slider-vertical-capsule-label'),
      ),
      SliderVerticalExampleType.capsuleScaleRange => verticalSlider(
        slider: TRangeSlider(
          key: const ValueKey('slider-vertical-capsule-scale-range'),
          value: _verticalCapsuleScaleRange,
          min: 0,
          max: 100,
          divisions: 5,
          variant: TSliderVariant.capsule,
          onChanged: (value) =>
              setState(() => _verticalCapsuleScaleRange = value),
        ),
        capsule: true,
        showMarks: true,
        marksKey: const ValueKey('slider-vertical-capsule-scale-labels'),
        extraSpace: 18,
      ),
    };
  }

  double _vertical = 35;

  static String _integer(double value) => value.round().toString();

  RangeValues _verticalScaleRange = const RangeValues(20, 60);

  double _verticalCapsule = 35;

  RangeValues _verticalCapsuleScaleRange = const RangeValues(20, 80);

  @override
  Widget build(BuildContext context) {
    return _buildVertical(context);
  }
}

enum SliderVerticalExampleType {
  single,
  scaleRange,
  capsule,
  capsuleScaleRange,
}
