import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'badge')
class BubbleBadgeExample extends StatelessWidget {
  const BubbleBadgeExample({super.key});

  Widget _buildBubbleBadge(BuildContext context) => TBadge(
    label: '领取积分',
    variant: TBadgeVariant.bubble,
    offset: const Offset(8, 0),
    child: TButton(
      shape: TButtonShape.square,
      size: TButtonSize.large,
      icon: const Icon(TIcons.shop),
      onPressed: () {},
    ),
  );

  @override
  Widget build(BuildContext context) {
    return _buildBubbleBadge(context);
  }
}
