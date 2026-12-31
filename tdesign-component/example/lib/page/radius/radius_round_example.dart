import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'radius')
class RadiusRoundExample extends StatelessWidget {
  const RadiusRoundExample({super.key});

  Widget _buildRadiusRound(BuildContext context) {
    // 胶囊型，数值设置较大
    return Container(
      decoration: BoxDecoration(
        color: context.tTheme.brandColor,
        borderRadius: BorderRadius.circular(context.tTheme.radiusRound),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildRadiusRound(context);
  }
}
