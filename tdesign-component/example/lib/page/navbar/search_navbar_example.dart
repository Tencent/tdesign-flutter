import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import '../../annotation/example_code.dart';

@ExampleCode(group: 'navbar')
class SearchNavbarExample extends StatelessWidget {
  const SearchNavbarExample({super.key});

  Widget _searchNavbar(BuildContext context) {
    return Theme(
      data: Theme.of(
        context,
      ).mergeExtension(const TNavBarThemeData(titleMargin: 0)),
      child: TNavBar(
        key: const Key('navbar-demo-search'),
        centerTitle: false,
        title: TSearchBar(
          variant: TSearchBarVariant.round,
          hintText: '搜索预设文案',
          onChanged: (String text) {
            debugPrintSynchronously('input：$text');
          },
        ),
        actions: [
          TNavBarItem(
            icon: TIcons.home,
            iconSize: 24,
            onTap: () => TToast.showText('点击了首页', context: context),
          ),
          TNavBarItem(
            icon: TIcons.ellipsis,
            iconSize: 24,
            onTap: () => TToast.showText('点击了更多', context: context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _searchNavbar(context);
  }
}
