import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'button')
class DisablePrimaryFillButtonExample extends StatelessWidget {
  const DisablePrimaryFillButtonExample({super.key});

  TButton _buildDisablePrimaryFillButton(BuildContext context) {
    return const TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.fill,
      colorPreset: TButtonColorPreset.primary,
      onPressed: null,
      child: Text('填充按钮'),
    );
  }

  TButton _buildDisableLightFillButton(BuildContext context) {
    return const TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.fill,
      colorPreset: TButtonColorPreset.light,
      onPressed: null,
      child: Text('填充按钮'),
    );
  }

  TButton _buildDisableDefaultFillButton(BuildContext context) {
    return const TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.fill,
      colorPreset: TButtonColorPreset.defaultTheme,
      onPressed: null,
      child: Text('填充按钮'),
    );
  }

  TButton _buildDisablePrimaryStrokeButton(BuildContext context) {
    return const TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.outline,
      colorPreset: TButtonColorPreset.primary,
      onPressed: null,
      child: Text('描边按钮'),
    );
  }

  TButton _buildDisablePrimaryTextButton(BuildContext context) {
    return const TButton(
      size: TButtonSize.large,
      variant: TButtonVariant.text,
      colorPreset: TButtonColorPreset.primary,
      onPressed: null,
      child: Text('文字按钮'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          Builder(builder: _buildDisablePrimaryFillButton),
          Builder(builder: _buildDisableLightFillButton),
          Builder(builder: _buildDisableDefaultFillButton),
          Builder(builder: _buildDisablePrimaryStrokeButton),
          Builder(builder: _buildDisablePrimaryTextButton),
        ],
      ),
    );
  }
}
