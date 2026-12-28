import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../annotation/example_code.dart';
import 'cascader_design_demo.dart';

@ExampleCode(group: 'cascader', includes: ['cascader_design_demo.dart'])
class CascaderKeysExample extends StatelessWidget {
  const CascaderKeysExample({super.key});

  @override
  Widget build(BuildContext context) {
    return const CascaderDesignDemo(
      id: 'horizontal-locator',
      variant: TCascaderVariant.tab,
    );
  }
}
