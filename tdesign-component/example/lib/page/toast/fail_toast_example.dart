import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'toast')
class FailToastExample extends StatelessWidget {
  const FailToastExample({super.key});

  Widget _buildFailToast(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TButton(
        size: TButtonSize.large,
        variant: TButtonVariant.outline,
        colorPreset: TButtonColorPreset.primary,
        onPressed: () {
          TToast.showFail(
            '错误文案',
            direction: IconTextDirection.vertical,
            context: context,
          );
        },
        child: const Text('错误提示'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildFailToast(context);
  }
}
