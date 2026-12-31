import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart' hide TIcons;
import '../../annotation/example_code.dart';

@ExampleCode(group: 'icon')
class IconFromNameExample extends StatelessWidget {
  const IconFromNameExample({super.key});

  Widget _buildFromName(BuildContext context) {
    // 通过图标名查找（内部查找 TIcons.allIconsMap）
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TIcon.fromName('home_filled'),
        const SizedBox(width: 16),
        TIcon.fromName('heart_filled', color: context.tTheme.errorColor),
        const SizedBox(width: 16),
        TIcon.fromName('star_filled', color: context.tTheme.warningColor),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildFromName(context);
  }
}
