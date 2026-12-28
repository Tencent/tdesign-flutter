import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../annotation/example_code.dart';

@ExampleCode(group: 'fab')
class FabIconOnlyExample extends StatelessWidget {
  const FabIconOnlyExample({super.key, required this.onSelected});

  final VoidCallback onSelected;

  static Widget buildFab(VoidCallback onPressed) {
    return TFab(onPressed: onPressed, semanticLabel: '增加');
  }

  @override
  Widget build(BuildContext context) => _selector('纯图标悬浮按钮');

  Widget _selector(String text) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: SizedBox(
      width: double.infinity,
      child: TButton(
        size: TButtonSize.large,
        variant: TButtonVariant.outline,
        colorPreset: TButtonColorPreset.primary,
        onPressed: onSelected,
        child: Text(text),
      ),
    ),
  );
}
