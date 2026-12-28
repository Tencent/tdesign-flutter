import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'button')
class DefaultFillButtonExample extends StatelessWidget {
  const DefaultFillButtonExample({super.key});
  TButton _buildDefaultFillButton(BuildContext context) {
    return TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.fill,
      colorPreset: TButtonColorPreset.defaultTheme,
      onPressed: () => _onTap(context),
      child: const Text('填充按钮'),
    );
  }

  TButton _buildDefaultStrokeButton(BuildContext context) {
    return TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.outline,
      colorPreset: TButtonColorPreset.defaultTheme,
      onPressed: () => _onTap(context),
      child: const Text('描边按钮'),
    );
  }

  TButton _buildDefaultTextButton(BuildContext context) {
    return TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.text,
      colorPreset: TButtonColorPreset.defaultTheme,
      onPressed: () => _onTap(context),
      child: const Text('文字按钮'),
    );
  }

  TButton _buildPrimaryFillButton(BuildContext context) {
    return TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.fill,
      colorPreset: TButtonColorPreset.primary,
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

  TButton _buildDangerFillButton(BuildContext context) {
    return TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.fill,
      colorPreset: TButtonColorPreset.danger,
      onPressed: () => _onTap(context),
      child: const Text('填充按钮'),
    );
  }

  TButton _buildDangerStrokeButton(BuildContext context) {
    return TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.outline,
      colorPreset: TButtonColorPreset.danger,
      onPressed: () => _onTap(context),
      child: const Text('描边按钮'),
    );
  }

  TButton _buildDangerTextButton(BuildContext context) {
    return TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.text,
      colorPreset: TButtonColorPreset.danger,
      onPressed: () => _onTap(context),
      child: const Text('文字按钮'),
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

  TButton _buildLightStrokeButton(BuildContext context) {
    return TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.outline,
      colorPreset: TButtonColorPreset.light,
      onPressed: () => _onTap(context),
      child: const Text('描边按钮'),
    );
  }

  TButton _buildLightTextButton(BuildContext context) {
    return TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.text,
      colorPreset: TButtonColorPreset.light,
      onPressed: () => _onTap(context),
      child: const Text('文字按钮'),
    );
  }

  void _onTap(BuildContext context) {
    TToast.showText('点击了按钮', context: context);
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 16,
      children: [
        Builder(builder: _buildDefaultFillButton),
        Builder(builder: _buildDefaultStrokeButton),
        Builder(builder: _buildDefaultTextButton),
        Builder(builder: _buildPrimaryFillButton),
        Builder(builder: _buildPrimaryStrokeButton),
        Builder(builder: _buildPrimaryTextButton),
        Builder(builder: _buildDangerFillButton),
        Builder(builder: _buildDangerStrokeButton),
        Builder(builder: _buildDangerTextButton),
        Builder(builder: _buildLightFillButton),
        Builder(builder: _buildLightStrokeButton),
        Builder(builder: _buildLightTextButton),
      ],
    );
  }
}
