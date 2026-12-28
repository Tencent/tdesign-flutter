import 'package:flutter/material.dart';

import '../../components/button/t_button.dart';
import '../../components/button/t_button_theme_data.dart';
import '../../components/button/t_button_types.dart';
import '../../theme/t_colors.dart';
import '../../theme/t_internal_material.dart';
import '../../theme/t_shadows.dart';
import '../../theme/t_theme.dart';
import '../text/t_text_styled.dart';
import 't_fab_defaults.dart';
import 't_fab_layout.dart';

/// TFab 唯一样式 resolve 入口
///
/// - [resolveLayout]：将构造器扁平参数 + Theme + 安全区组装为 [TFabLayout]
/// - [resolveButton]：将 Fab 默认配置 + text/icon 组装为一颗 [TButton]
class TFabResolve {
  TFabResolve._(); // coverage:ignore-line

  /// 组装定位层模型
  static TFabLayout resolveLayout({
    required double? right,
    required double? bottom,
    required TFabDragAxis? draggable,
    required TFabMagnet? magnet,
    required TFabBounds? xBounds,
    required TFabBounds? yBounds,
    required double? themeDefaultRight,
    required double? themeDefaultBottom,
    required TFabBounds? themeDefaultXBounds,
    required TFabBounds? themeDefaultYBounds,
    required EdgeInsets safePadding,
  }) {
    final effectiveRight =
        right ?? themeDefaultRight ?? TFabDefaults.defaultRight;
    final effectiveBottom =
        bottom ?? themeDefaultBottom ?? TFabDefaults.defaultBottom;
    final adjustedRight = effectiveRight + safePadding.right;
    final adjustedBottom = effectiveBottom + safePadding.bottom;

    return TFabLayout(
      right: adjustedRight,
      bottom: adjustedBottom,
      draggable: draggable,
      magnet: magnet,
      xBounds: xBounds ?? themeDefaultXBounds,
      yBounds: yBounds ?? themeDefaultYBounds,
      safePadding: safePadding,
    );
  }

  /// 组装内嵌 TButton
  ///
  /// shape 推导（对齐 fab.md §1）：
  /// - 纯图标（text 空）→ `TButtonShape.circle`
  /// - 有 text → `TButtonShape.round`
  static Widget resolveButton({
    required String? text,
    required Widget? icon,
    required VoidCallback? onPressed,
    required BuildContext context,
    VoidCallback? onLongPress,
  }) {
    final hasText = text != null && text.isNotEmpty;
    final effectiveIcon =
        icon ?? const TInternalIcon(TFabDefaults.defaultIconData);

    // shape 推导：纯图标=圆形，有文字=胶囊形。
    final effectiveShape = TFabDefaults.shapeForText(hasText);

    final tButton = TButton(
      icon: effectiveIcon,
      size: TFabDefaults.defaultSize,
      variant: TFabDefaults.defaultVariant,
      colorPreset: TFabDefaults.defaultColorPreset,
      shape: effectiveShape,
      onPressed: onPressed,
      onLongPress: onLongPress,
      child: hasText
          ? Builder(
              builder: (context) => TTextStyled(
                text,
                centerLeading: true,
                style: DefaultTextStyle.of(context).style,
                selectionColor: context.tTheme.brandColor.withValues(
                  alpha: 0.4,
                ),
              ),
            )
          : null,
    );

    // TFab 默认动作层拥有完整规格；完整自定义通过 TFab.child 组合，避免父级
    // TButtonThemeData 的 padding/gradient 等字段意外改变 Fab 基线。
    const fabBtnTheme = TButtonThemeData(iconTextSpacing: 4.0);

    final shadowShape = switch (effectiveShape) {
      TButtonShape.circle => const CircleBorder(),
      TButtonShape.round => const StadiumBorder(),
      _ => const RoundedRectangleBorder(),
    };

    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shadowShape,
        shadows: context.tTheme.shadow2 ?? const [],
      ),
      child: Theme(
        data: Theme.of(context).mergeExtension(fabBtnTheme),
        child: tButton,
      ),
    );
  }
}
