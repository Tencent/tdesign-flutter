import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'toast')
class WarningToastExample extends StatelessWidget {
  const WarningToastExample({super.key});

  Widget _buildWarningToast(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TButton(
        size: TButtonSize.large,
        variant: TButtonVariant.outline,
        colorPreset: TButtonColorPreset.primary,
        onPressed: () {
          TToast.showWarning(
            '警告文案',
            direction: IconTextDirection.vertical,
            context: context,
          );
        },
        child: const Text('警告提示'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildWarningToast(context);
  }
}
