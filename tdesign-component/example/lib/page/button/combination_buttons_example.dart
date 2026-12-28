import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'button')
class CombinationButtonsExample extends StatelessWidget {
  const CombinationButtonsExample({super.key});
  Widget _buildCombinationButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: TButton(
              size: TButtonSize.large,
              variant: TButtonVariant.fill,
              colorPreset: TButtonColorPreset.light,
              onPressed: () => _onTap(context),
              child: const Text('填充按钮'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TButton(
              size: TButtonSize.large,
              variant: TButtonVariant.fill,
              colorPreset: TButtonColorPreset.primary,
              onPressed: () => _onTap(context),
              child: const Text('填充按钮'),
            ),
          ),
        ],
      ),
    );
  }

  void _onTap(BuildContext context) {
    TToast.showText('点击了按钮', context: context);
  }

  @override
  Widget build(BuildContext context) {
    return Builder(builder: _buildCombinationButtons);
  }
}
