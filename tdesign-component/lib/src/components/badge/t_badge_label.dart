import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart';

import '../../theme/t_radius.dart';
import '../../theme/t_theme.dart';
import 't_badge_defaults.dart';
import 't_badge_theme_data.dart';

/// Badge 包内部使用的预设标签形状。
///
/// 该类型不导出到组件公共 API；TBadge 负责把公开的 variant 映射到这里。
@internal
enum TBadgeLabelShape { circle, dot, square, bubble }

/// 渲染 TDesign 自有几何的徽标标签。
///
/// Material [Badge] 只负责标准圆形与圆点的外层容器。square、bubble 必须直接
/// 渲染该 Widget，避免 Material [Badge] 固定的 [StadiumBorder] 再次裁剪形状。
@internal
class TBadgeLabel extends StatelessWidget {
  const TBadgeLabel({
    super.key,
    required this.shape,
    required this.visible,
    required this.label,
    required this.backgroundColor,
    required this.borderColor,
    required this.borderWidth,
    required this.padding,
    required this.height,
    required this.dotSize,
  });

  final TBadgeLabelShape shape;
  final bool visible;
  final Widget? label;
  final Color backgroundColor;
  final Color borderColor;
  final double borderWidth;
  final EdgeInsetsGeometry padding;
  final double height;
  final double dotSize;

  @override
  Widget build(BuildContext context) {
    if (!visible) {
      return const SizedBox.shrink();
    }

    final isDot = shape == TBadgeLabelShape.dot;
    final minHeight = isDot ? dotSize : height;
    final minWidth = switch (shape) {
      TBadgeLabelShape.bubble => 0.0,
      TBadgeLabelShape.dot => dotSize,
      _ => height,
    };
    final borderRadius = switch (shape) {
      // The supplied design's 3px radius-default uses Flutter's small tier.
      TBadgeLabelShape.square => BorderRadius.circular(
        context.tTheme.radiusSmall,
      ),
      TBadgeLabelShape.bubble =>
        Theme.of(context).extension<TBadgeThemeData>()?.bubbleBorderRadius ??
            TBadgeDefaults.bubbleBorderRadius,
      _ => BorderRadius.circular(999),
    };

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight, minWidth: minWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor,
          border: borderWidth > 0
              ? Border.all(color: borderColor, width: borderWidth)
              : null,
          borderRadius: borderRadius,
        ),
        child: Padding(
          padding: isDot ? EdgeInsets.zero : padding,
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            child: isDot ? null : label,
          ),
        ),
      ),
    );
  }
}
