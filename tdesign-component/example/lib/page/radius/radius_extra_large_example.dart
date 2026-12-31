import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'radius')
class RadiusExtraLargeExample extends StatelessWidget {
  const RadiusExtraLargeExample({super.key});

  Widget _buildRadiusExtraLarge(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.tTheme.brandColor,
        borderRadius: BorderRadius.circular(context.tTheme.radiusExtraLarge),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildRadiusExtraLarge(context);
  }
}
