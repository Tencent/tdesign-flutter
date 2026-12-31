import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'toast')
class HideToastExample extends StatelessWidget {
  const HideToastExample({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TButton(
        size: TButtonSize.large,
        variant: TButtonVariant.outline,
        colorPreset: TButtonColorPreset.primary,
        onPressed: () {
          TToast.dismissToast('manual-close-demo');
        },
        child: const Text('关闭提示'),
      ),
    );
  }
}
