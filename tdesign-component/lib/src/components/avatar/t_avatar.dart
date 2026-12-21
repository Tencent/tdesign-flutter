import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter_icons/tdesign_flutter_icons.dart' show TIcons;

import '../../theme/t_colors.dart';
import '../../theme/t_internal_material.dart';
import '../../theme/t_radius.dart';
import '../../theme/t_theme.dart';
import '../text/t_text.dart';
import '../text/t_text_label_slot.dart';
import '../text/t_text_resolve.dart';
import '../text/t_text_style_scope.dart';
import 't_avatar_defaults.dart';
import 't_avatar_theme_data.dart';
import 't_avatar_types.dart';

class TAvatar extends StatelessWidget {
  const TAvatar({
    this.image,
    this.child,
    this.size,
    this.shape,
    this.fit = BoxFit.cover,
    this.onTap,
    super.key,
  });

  /// 头像图片。
  final ImageProvider<Object>? image;

  /// 头像内容。
  ///
  /// 直接 Text/TText 默认在圆角安全区域内单行省略，外尺寸不随文字增长。
  /// 继承系统字号；高度不足时仅缩小文字槽，完整文案保留在无障碍语义中。
  /// 空间不足时（例如小头像或大字号）可能仅显示居中的省略图标；
  /// 文案末尾仍使用原生省略号，不保证完整字号和文案同时可见。
  /// 显式段落配置、富文本及自定义 Widget 由调用方控制布局。
  final Widget? child;

  /// 头像尺寸；未设置时继承所在头像组的尺寸，独立使用时默认为中号。
  final TAvatarSize? size;

  /// 头像形状；未设置时使用圆形默认值。
  final TAvatarShape? shape;

  /// 图片填充方式。
  final BoxFit fit;

  /// 点击回调；为空时头像不创建点击行为。
  final GestureTapCallback? onTap;

  double _dimension(BuildContext context, TAvatarSize resolvedSize) {
    final theme = Theme.of(context).extension<TAvatarThemeData>();
    return theme?.resolveDimension(resolvedSize, token: context.tTheme) ??
        TAvatarDefaults.dimensionFor(resolvedSize, token: context.tTheme);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<TAvatarThemeData>();
    final resolvedSize =
        size ??
        _AvatarGroupSizeScope.maybeOf(context)?.size ??
        TAvatarSize.medium;
    final resolvedShape = shape ?? TAvatarShape.circle;
    final dimension = _dimension(context, resolvedSize);
    final radius = resolvedShape == TAvatarShape.circle
        ? theme?.resolveCircleBorderRadius(context.tTheme.radiusCircle) ??
              context.tTheme.radiusCircle
        : theme?.resolveSquareBorderRadius(context.tTheme.radiusDefault) ??
              context.tTheme.radiusDefault;
    final resolvedForegroundColor =
        theme?.foregroundColor ?? context.tTheme.brandColor;
    final resolvedTextStyle = TAvatarDefaults.textStyleFor(
      resolvedSize,
      token: context.tTheme,
    ).copyWith(color: resolvedForegroundColor);
    final content =
        child ??
        TInternalIcon(
          TIcons.user,
          size:
              theme?.resolveIconSize(resolvedSize, token: context.tTheme) ??
              TAvatarDefaults.iconSizeFor(resolvedSize, token: context.tTheme),
          color: resolvedForegroundColor,
        );

    final avatar = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ColoredBox(
        color: theme?.backgroundColor ?? context.tTheme.brandColorLightActive,
        child: SizedBox.square(
          dimension: dimension,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: TTextStyleScope(
                  style: TTextResolve.resolve(
                    context: context,
                    style: resolvedTextStyle,
                  ),
                  child: TInternalIconTheme.merge(
                    data: IconThemeData(color: resolvedForegroundColor),
                    child: _AvatarLabel(radius: radius, child: content),
                  ),
                ),
              ),
              if (image != null)
                Image(
                  image: image!,
                  fit: fit,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      ),
    );

    if (onTap == null) {
      return avatar;
    }
    return GestureDetector(onTap: onTap, child: avatar);
  }
}

// Only component-owned plain text gets bounded label layout. Rich/custom content
// and explicit paragraph choices retain caller ownership.
class _AvatarLabel extends StatelessWidget {
  const _AvatarLabel({required this.radius, required this.child});

  final double radius;
  final Widget child;

  static final _lineBreaks = RegExp(r'[\r\n\u2028\u2029]+');

  @override
  Widget build(BuildContext context) {
    Text raw;
    if (child.runtimeType == Text && (child as Text).data != null) {
      raw = child as Text;
    } else if (child.runtimeType == TText && (child as TText).data != null) {
      raw = (child as TText).getRawText(context: context);
    } else {
      return child;
    }
    if (raw.strutStyle != null ||
        raw.textHeightBehavior != null ||
        DefaultTextStyle.of(context).textHeightBehavior != null ||
        DefaultTextHeightBehavior.maybeOf(context) != null ||
        (raw.maxLines != null && raw.maxLines != 1) ||
        raw.softWrap == true ||
        (raw.overflow != null && raw.overflow != TextOverflow.ellipsis) ||
        (raw.style?.overflow != null &&
            raw.style?.overflow != TextOverflow.ellipsis)) {
      return child;
    }
    final configuredHeight = child is TText
        ? (child as TText).style?.height ?? (child as TText).font?.height
        : (child as Text).style?.height;
    final nativeMetrics = configuredHeight == null;
    if (nativeMetrics) {
      final inherited = DefaultTextStyle.of(context).style;
      final resolved = raw.style?.inherit == false
          ? raw.style!
          : inherited.merge(raw.style);
      // Use the font's own line box so native ellipsis does not clip fallback
      // glyphs to the former height: 1. Explicit caller line metrics still win.
      raw = _copyText(
        raw,
        raw.data!,
        style: resolved.copyWith(
          height: kTextHeightNone,
          leadingDistribution: TextLeadingDistribution.even,
        ),
      );
    }
    final normalized = raw.data!.replaceAll(_lineBreaks, ' ');
    final label = normalized == raw.data
        ? (nativeMetrics ? raw : child)
        : _copyText(
            raw,
            normalized,
            semanticsLabel: raw.semanticsLabel ?? raw.data,
          );
    // Include the actual ellipsis glyph in the font envelope as it may use a
    // fallback font. Fitting this height prevents clipping native glyph ink.
    final extent = TTextLabelSlot.naturalSize(
      context,
      _copyText(raw, '$normalized…'),
      defaults: DefaultTextStyle.of(context).style,
      maxLines: 1,
    )!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final corner = radius.clamp(0.0, constraints.biggest.shortestSide / 2);
        final inset = corner * (1 - 1 / math.sqrt2);
        final height = math.min(
          extent.height,
          constraints.maxHeight - 2 * inset,
        );
        // A short line can use the wider middle of a rounded rectangle. Keep
        // the existing vertical budget, then find the horizontal chord at the
        // line's top/bottom edge instead of always using an inscribed square.
        final reach = math.max(
          0.0,
          height / 2 - (constraints.maxHeight / 2 - corner),
        );
        final horizontalInset =
            corner - math.sqrt(math.max(0.0, corner * corner - reach * reach));
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalInset,
            vertical: (constraints.maxHeight - height) / 2,
          ),
          child: LayoutBuilder(
            builder: (context, available) {
              if (available.maxWidth <= 0 ||
                  available.maxHeight <= 0 ||
                  extent.height <= 0) {
                return const SizedBox.shrink();
              }
              final fit = math.min(1.0, available.maxHeight / extent.height);
              final width = available.maxWidth / fit;
              final visible = _visibleLabel(
                context,
                raw,
                normalized,
                label,
                width,
              );
              return FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: width,
                  height: extent.height,
                  child: Center(
                    child: DefaultTextStyle.merge(
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      child: TTextLabelSlot(singleLine: true, child: visible),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _visibleLabel(
    BuildContext context,
    Text raw,
    String normalized,
    Widget label,
    double width,
  ) {
    final inherited = DefaultTextStyle.of(context);
    var style = raw.style?.inherit == false
        ? raw.style!
        : inherited.style.merge(raw.style);
    if (MediaQuery.boldTextOf(context)) {
      style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final painter = TextPainter(
      text: TextSpan(text: normalized, style: style),
      textDirection: raw.textDirection ?? Directionality.of(context),
      textScaler: raw.textScaler ?? MediaQuery.textScalerOf(context),
      locale: raw.locale ?? Localizations.maybeLocaleOf(context),
      maxLines: 1,
      ellipsis: '…',
    );
    try {
      painter.layout(maxWidth: width);
      // Native ellipsis can leave an empty line when no source glyph fits.
      // Center an existing icon for a standalone marker, retaining the full name.
      if (painter.didExceedMaxLines &&
          painter
              .getBoxesForSelection(
                TextSelection(baseOffset: 0, extentOffset: normalized.length),
              )
              .isEmpty) {
        return Semantics(
          key: raw.key,
          label: raw.semanticsLabel ?? raw.data,
          identifier: raw.semanticsIdentifier,
          textDirection: raw.textDirection ?? Directionality.of(context),
          excludeSemantics: true,
          child: TInternalIcon(
            TIcons.ellipsis,
            size: (raw.textScaler ?? MediaQuery.textScalerOf(context)).scale(
              style.fontSize ?? 14,
            ),
            color: style.foreground?.color ?? style.color,
          ),
        );
      }
      return label;
    } finally {
      painter.dispose();
    }
  }

  Text _copyText(
    Text raw,
    String data, {
    String? semanticsLabel,
    TextStyle? style,
  }) => Text(
    data,
    key: raw.key,
    style: style ?? raw.style,
    strutStyle: raw.strutStyle,
    textAlign: raw.textAlign,
    textDirection: raw.textDirection,
    locale: raw.locale,
    softWrap: raw.softWrap,
    overflow: raw.overflow,
    textScaler: raw.textScaler,
    maxLines: raw.maxLines,
    semanticsLabel: semanticsLabel ?? raw.semanticsLabel,
    semanticsIdentifier: raw.semanticsIdentifier,
    textWidthBasis: raw.textWidthBasis,
    textHeightBehavior: raw.textHeightBehavior,
    selectionColor: raw.selectionColor,
  );
}

/// 叠放头像组。
///
/// 头像组只负责布局，不解析图片来源或缓存成员状态。
/// 当成员是 [TAvatar] 时，其 [TAvatar.shape] 同时决定成员外框与裁剪形状；
/// 其他 Widget 使用圆形默认值。
/// 组尺寸由首个可见且显式设置 [TAvatar.size] 的成员确定，未设置时为中号；
/// 成员自己的显式尺寸始终优先，未设置的成员和折叠头像继承组尺寸。
/// 默认按 8 逻辑像素重叠，所有成员使用按尺寸区分的描边与阴影；
/// 可通过 [TAvatarThemeData] 调整这些视觉值。
/// 按成员固定边长排列；父级宽度不足时可横向滚动。
class TAvatarGroup extends StatelessWidget {
  const TAvatarGroup({
    required this.children,
    this.maxCount,
    this.overflow,
    this.spacing,
    this.cascading = TAvatarGroupCascading.endUp,
    super.key,
  }) : assert(maxCount == null || maxCount > 0),
       assert(spacing == null || (spacing >= 0 && spacing != double.infinity));

  /// 头像列表。
  final List<Widget> children;

  /// 最多显示的原始头像数量；为空时显示全部，非空时必须大于 0。
  /// 若发生截断且提供了 [overflow]，会额外显示一个折叠头像。
  final int? maxCount;

  /// 发生截断时显示在末尾的内容。
  final Widget? overflow;

  /// 相邻头像的重叠宽度；非空时必须是有限、非负值，布局时限制到成员边长。
  /// 为空时使用组件主题，最终回退为 8 逻辑像素。
  final double? spacing;

  /// 头像组成员的层叠方向，使用 start/end 语义并跟随文字方向。
  final TAvatarGroupCascading cascading;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context).extension<TAvatarThemeData>();
    final count = maxCount == null
        ? children.length
        : maxCount!.clamp(1, children.length);
    final visible = children.take(count).toList(growable: true);
    if (count < children.length && overflow != null) {
      visible.add(overflow!);
    }
    final groupSize =
        children
            .take(count)
            .whereType<TAvatar>()
            .fold<TAvatarSize?>(
              null,
              (result, avatar) => result ?? avatar.size,
            ) ??
        TAvatarSize.medium;
    final dimensions = visible.map((child) {
      final size = child is TAvatar ? child.size ?? groupSize : groupSize;
      final requested = child is TAvatar
          ? child._dimension(context, size)
          : theme?.resolveDimension(size, token: context.tTheme) ??
                TAvatarDefaults.dimensionFor(size, token: context.tTheme);
      return requested.isFinite && requested > 0
          ? requested
          : TAvatarDefaults.dimensionFor(size, token: context.tTheme);
    }).toList();
    final resolvedDimension = dimensions.reduce((a, b) => a > b ? a : b);
    final requestedOverlap =
        spacing ??
        theme?.resolveGroupSpacing(resolvedDimension) ??
        TAvatarDefaults.groupSpacing;
    final overlap = requestedOverlap.isFinite
        ? requestedOverlap.clamp(0, resolvedDimension).toDouble()
        : TAvatarDefaults.groupSpacing.clamp(0, resolvedDimension).toDouble();
    final positions = <double>[];
    var width = 0.0;
    for (var index = 0; index < dimensions.length; index++) {
      positions.add(width);
      width += dimensions[index];
      if (index < dimensions.length - 1) {
        width -= overlap.clamp(0, dimensions[index]).toDouble();
      }
    }
    final indexes = List.generate(visible.length, (index) => index);
    final paintOrder = cascading == TAvatarGroupCascading.startUp
        ? indexes.reversed
        : indexes;

    return TInternalScrollScope(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: width,
          height: resolvedDimension,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final index in paintOrder)
                PositionedDirectional(
                  start: positions[index],
                  top: (resolvedDimension - dimensions[index]) / 2,
                  child: _buildMember(
                    context,
                    visible[index],
                    theme,
                    dimensions[index],
                    groupSize,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMember(
    BuildContext context,
    Widget child,
    TAvatarThemeData? theme,
    double resolvedDimension,
    TAvatarSize groupSize,
  ) {
    final shape = _shapeForChild(child);
    final memberSize = child is TAvatar ? child.size ?? groupSize : groupSize;
    final requestedBorderWidth =
        theme?.resolveGroupBorderWidth(memberSize) ??
        TAvatarDefaults.groupBorderWidthFor(memberSize);
    final borderWidth = requestedBorderWidth.isFinite
        ? requestedBorderWidth.clamp(0, resolvedDimension / 2).toDouble()
        : TAvatarDefaults.groupBorderWidthFor(
            memberSize,
          ).clamp(0, resolvedDimension / 2).toDouble();
    final squareRadius =
        theme?.resolveSquareBorderRadius(context.tTheme.radiusDefault) ??
        context.tTheme.radiusDefault;
    final radius = shape == TAvatarShape.circle
        ? theme?.resolveCircleBorderRadius(context.tTheme.radiusCircle) ??
              context.tTheme.radiusCircle
        : squareRadius;
    final isFullCircle =
        shape == TAvatarShape.circle && radius >= resolvedDimension / 2;
    final decorationShape = isFullCircle ? BoxShape.circle : BoxShape.rectangle;
    final decorationRadius = decorationShape == BoxShape.rectangle
        ? BorderRadius.circular(radius)
        : null;
    final borderDecoration = BoxDecoration(
      shape: decorationShape,
      borderRadius: decorationRadius,
      border: Border.all(
        color: theme?.groupBorderColor ?? context.tTheme.bgColorContainer,
        width: borderWidth,
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: decorationShape,
        borderRadius: decorationRadius,
        boxShadow: [theme?.groupShadow ?? TAvatarDefaults.groupShadow],
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: borderDecoration,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: SizedBox.square(
            dimension: resolvedDimension,
            child: _AvatarGroupSizeScope(size: groupSize, child: child),
          ),
        ),
      ),
    );
  }

  TAvatarShape _shapeForChild(Widget child) {
    if (child is TAvatar) {
      return child.shape ?? TAvatarShape.circle;
    }
    return TAvatarShape.circle;
  }
}

class _AvatarGroupSizeScope extends InheritedWidget {
  const _AvatarGroupSizeScope({required this.size, required super.child});

  final TAvatarSize size;

  static _AvatarGroupSizeScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AvatarGroupSizeScope>();

  @override
  bool updateShouldNotify(_AvatarGroupSizeScope oldWidget) =>
      size != oldWidget.size;
}
