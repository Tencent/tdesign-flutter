import 'package:material_ui/material_ui.dart';

import '../../theme/t_colors.dart';
import '../../theme/t_fonts.dart';
import '../../theme/t_internal_material.dart';
import '../../theme/t_radius.dart';
import '../../theme/t_theme.dart';
import '../text/t_text_style_scope.dart';
import 't_cell.dart';
import 't_cell_theme_data.dart';

/// 单元格包装构建器。
/// [context] 单元格组的构建上下文。
/// [cell] 当前待包装的单元格。
/// [index] 单元格在组内的索引，从 0 开始。
///
/// ## 返回值
/// 包装后的单元格内容。
typedef TCellGroupBuilder =
    Widget Function(BuildContext context, TCell cell, int index);

/// 单元格组。
class TCellGroup extends StatelessWidget {
  const TCellGroup({
    required this.cells,
    this.title,
    this.variant,
    this.builder,
    this.scrollable = false,
    super.key,
  });

  /// 单元格列表。
  final List<TCell> cells;

  /// 组标题。
  final Widget? title;

  /// 组视觉形态；未设置时为 [TCellGroupVariant.standard]。
  final TCellGroupVariant? variant;

  /// 自定义单元格外层构建器。
  final TCellGroupBuilder? builder;

  /// 是否使用可滚动列表。
  ///
  /// 父级提供确定高度时，列表撑满剩余空间并可滚动；父级高度为无界时
  /// （如放在 [SingleChildScrollView] 或 [Column] 中）按内容高度展示，不再滚动。
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<TCellThemeData>();
    final groupBorder = theme?.groupBordered ?? false
        ? Border.all(
            color: theme?.groupBorderColor ?? context.tTheme.componentStroke,
          )
        : null;
    BorderRadius? cardRadius;
    if (variant == TCellGroupVariant.card) {
      final fallbackRadius = BorderRadius.circular(context.tTheme.radiusLarge);
      cardRadius =
          theme?.resolveCardBorderRadius(fallbackRadius) ?? fallbackRadius;
    }
    final children = [
      for (var index = 0; index < cells.length; index++)
        _withDivider(
          context,
          theme,
          builder?.call(context, cells[index], index) ?? cells[index],
          index,
        ),
    ];
    Widget buildGroup({required bool canExpand}) {
      final list = scrollable
          ? TInternalScrollScope(
              child: ListView(
                shrinkWrap: !canExpand,
                physics: canExpand
                    ? null
                    : const NeverScrollableScrollPhysics(),
                children: children,
              ),
            )
          : Column(mainAxisSize: MainAxisSize.min, children: children);
      final Widget content;
      final radius = cardRadius;
      if (radius == null) {
        content = Container(
          decoration: BoxDecoration(border: groupBorder),
          child: list,
        );
      } else {
        final cardPadding =
            theme?.cardPadding ?? const EdgeInsets.symmetric(horizontal: 16);
        final clippedList = ClipRRect(borderRadius: radius, child: list);
        content = Padding(
          // Keep the inset previously contributed by the container border.
          padding: cardPadding.add(groupBorder?.dimensions ?? EdgeInsets.zero),
          child: groupBorder == null
              ? clippedList
              : DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border: groupBorder,
                    borderRadius: radius,
                  ),
                  child: clippedList,
                ),
        );
      }
      return Column(
        mainAxisSize: canExpand ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: theme?.titlePadding ?? const EdgeInsets.all(16),
              child: TTextStyleScope(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: TextStyle(
                  color: context.tTheme.textColorPrimary,
                  fontSize: context.tTheme.fontBodyMedium?.size ?? 14,
                  height: context.tTheme.fontBodyMedium?.height,
                  fontWeight:
                      context.tTheme.fontBodyMedium?.fontWeight ??
                      FontWeight.w400,
                ).merge(theme?.groupTitleStyle),
                child: title!,
              ),
            ),
          if (canExpand) Expanded(child: content) else content,
        ],
      );
    }

    if (!scrollable) {
      return buildGroup(canExpand: false);
    }
    // Only scrollable groups depend on the parent's available height.
    // Keep intrinsic sizing available for non-scrollable groups.
    return LayoutBuilder(
      builder: (context, constraints) =>
          buildGroup(canExpand: constraints.hasBoundedHeight),
    );
  }

  Widget _withDivider(
    BuildContext context,
    TCellThemeData? theme,
    Widget child,
    int index,
  ) {
    final isLast = index == cells.length - 1;
    if (isLast && !(theme?.showLastDivider ?? false)) {
      return child;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        TInternalDivider(
          height: 0.5,
          thickness: 0.5,
          indent: 16,
          color: theme?.borderColor ?? context.tTheme.componentStroke,
        ),
      ],
    );
  }
}
