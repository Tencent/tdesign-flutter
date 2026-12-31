import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../annotation/example_code.dart';

@ExampleCode(group: 'theme')
class ThemeFunctionColorExample extends StatelessWidget {
  const ThemeFunctionColorExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.tTheme;
    final defaults = TThemeData.defaultData();
    final keys = {
      ...theme.colorMap.keys,
      ...theme.refMap.keys,
      ...defaults.colorMap.keys,
      ...defaults.refMap.keys,
    };
    final entries = <MapEntry<String, Color>>[
      for (final prefix in const ['brand', 'error', 'warning', 'success'])
        for (final key in keys)
          if (key.startsWith(prefix))
            if (theme.colorMap[key] case final Color color)
              MapEntry(key, color),
    ];
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: entries.length,
      shrinkWrap: true,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final entry = entries[index];
        return Container(color: entry.value, child: TText(entry.key));
      },
    );
  }
}
