import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'button')
class PrimaryFillButtonExample extends StatelessWidget {
  const PrimaryFillButtonExample({super.key});
  TButton _buildPrimaryFillButton(BuildContext context) {
    return TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.fill,
      colorPreset: TButtonColorPreset.primary,
      onPressed: () => _onTap(context),
      child: const Text('填充按钮'),
    );
  }

  TButton _buildLightFillButton(BuildContext context) {
    return TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.fill,
      colorPreset: TButtonColorPreset.light,
      onPressed: () => _onTap(context),
      child: const Text('填充按钮'),
    );
  }

  TButton _buildDefaultFillButton(BuildContext context) {
    return TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.fill,
      colorPreset: TButtonColorPreset.defaultTheme,
      onPressed: () => _onTap(context),
      child: const Text('填充按钮'),
    );
  }

  TButton _buildPrimaryStrokeButton(BuildContext context) {
    return TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.outline,
      colorPreset: TButtonColorPreset.primary,
      onPressed: () => _onTap(context),
      child: const Text('描边按钮'),
    );
  }

  TButton _buildPrimaryTextButton(BuildContext context) {
    return TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.text,
      colorPreset: TButtonColorPreset.primary,
      onPressed: () => _onTap(context),
      child: const Text('文字按钮'),
    );
  }

  void _onTap(BuildContext context) {
    TToast.showText('点击了按钮', context: context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.topLeft,
      padding: const EdgeInsets.only(left: 16),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          Builder(builder: _buildPrimaryFillButton),
          Builder(builder: _buildLightFillButton),
          Builder(builder: _buildDefaultFillButton),
          Builder(builder: _buildPrimaryStrokeButton),
          Builder(builder: _buildPrimaryTextButton),
        ],
      ),
    );
  }
}
