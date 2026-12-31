import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'toast')
class SuccessToastExample extends StatelessWidget {
  const SuccessToastExample({super.key});

  Widget _buildSuccessToast(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TButton(
        size: TButtonSize.large,
        variant: TButtonVariant.outline,
        colorPreset: TButtonColorPreset.primary,
        onPressed: () {
          TToast.showSuccess(
            '成功文案',
            direction: IconTextDirection.vertical,
            context: context,
          );
        },
        child: const Text('成功提示'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildSuccessToast(context);
  }
}
