import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'toast')
class LoadingToastExample extends StatelessWidget {
  const LoadingToastExample({super.key});

  Widget _buildLoadingToast(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TButton(
        size: TButtonSize.large,
        variant: TButtonVariant.outline,
        colorPreset: TButtonColorPreset.primary,
        onPressed: () {
          TToast.showLoading(text: '加载中...', context: context);
        },
        child: const Text('加载状态'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildLoadingToast(context);
  }
}
