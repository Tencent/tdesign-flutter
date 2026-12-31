import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'toast')
class CoverToastExample extends StatelessWidget {
  const CoverToastExample({super.key});

  Widget _buildCoverToast(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TButton(
        size: TButtonSize.large,
        variant: TButtonVariant.outline,
        colorPreset: TButtonColorPreset.primary,
        onPressed: () {
          TToast.showText(
            '禁止滑动和点击',
            context: context,
            overlay: const TOverlayConfig(
              showOverlay: true,
              opacity: 0.4,
              preventScrollThrough: true,
            ),
          );
        },
        child: const Text('禁止滑动和点击'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildCoverToast(context);
  }
}
