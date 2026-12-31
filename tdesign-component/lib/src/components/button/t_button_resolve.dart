import 'package:flutter/material.dart';

import '../../theme/t_colors.dart';
import '../../theme/t_font_family.dart';
import '../../theme/t_fonts.dart';
import '../../theme/t_internal_material.dart';
import '../../theme/t_radius.dart';
import '../../theme/t_sizes.dart';
import '../../theme/t_theme.dart';
import '../text/t_text_resolve.dart';
import 't_button_theme_data.dart';
import 't_button_types.dart';

/// 按钮样式解析器
///
/// 优先级链：
/// TDesign Token → 实例结构选择 → 显式 style。
/// 这是唯一的 [ButtonStyle] merge 入口，build 内禁止内联 variant/colorPreset/shape merge。
class TButtonResolve {
  TButtonResolve._();

  /// 填充色上的标签色。
  ///
  /// 仅当填充色为浅色且反色文字本身为浅色时改用深色文字 [TColors.fontGray1]，
  /// 避免白字在浅色填充上读不清（例如主题生成器黄色预设 #f3b814 上白字仅
  /// 1.80:1）；其余填充保持 [TColors.textColorAnti]，包括显式配置为深色的反色文字。
  static Color _onFillColor(Color background, TThemeData tTheme) {
    final anti = tTheme.textColorAnti;
    if (background.computeLuminance() > 0.3 && anti.computeLuminance() > 0.5) {
      return tTheme.fontGray1;
    }
    return anti;
  }

  /// 解析最终的 [ButtonStyle]
  ///
  /// [variant] 按钮形态，决定 fill / outline / text / ghost 的基础样式链路。
  /// [colorPreset] 内置配色预设；为 null 时使用默认预设，不是 Material ColorScheme。
  /// [size] 尺寸规格，用于推导最小尺寸、内边距和默认字号。
  /// [icon] 图标内容；与 [hasChild] 一起决定图标尺寸。
  /// [hasChild] 是否存在文本或自定义内容，用于区分纯图标按钮与图文按钮。
  /// [shape] 结构形状选择。
  /// [instanceStyle] P0 实例样式，优先级最高，会覆盖所有 resolve 结果。
  /// [context] 当前构建上下文，用于读取 TDesign 全局 Token。
  /// [hasGradient] 是否启用渐变背景；启用时清理原生按钮背景和阴影。
  static ButtonStyle resolve({
    /// 按钮形态，决定 fill / outline / text / ghost 的基础样式链路。
    required TButtonVariant variant,

    /// 按钮结构形状。
    required TButtonShape shape,

    /// 语义色方案；为 null 时使用默认色方案，仅选择内置色板。
    required TButtonColorPreset? colorPreset,

    /// 尺寸规格，用于推导最小尺寸、内边距和默认字号。
    required TButtonSize size,

    /// 图标内容；与 `hasChild` 一起决定图标尺寸。
    required Widget? icon,

    /// 是否存在文本或自定义内容，用于区分纯图标按钮与图文按钮。
    required bool hasChild,

    /// P0 实例样式，优先级最高，会覆盖所有 resolve 结果。
    required ButtonStyle? instanceStyle,

    /// 当前构建上下文，用于读取 TDesign 全局 Token。
    required BuildContext context,

    /// 是否启用渐变背景；启用时清理原生按钮背景和阴影。
    required bool hasGradient,
  }) {
    final tTheme = context.tTheme;
    // 从 TDesign Token 解析内置配色预设。
    final colorStyle = _resolveColors(
      context: context,
      variant: variant,
      colorPreset: colorPreset ?? TButtonColorPreset.defaultTheme,
    );

    // 3. Token 默认 shape；实例形状选择决定布局。
    final tokenShapeStyle = _resolveShape(
      effectiveShape: TButtonShape.rectangle,
      tTheme: tTheme,
    );
    final selectedShapeStyle = _resolveShape(
      effectiveShape: shape,
      tTheme: tTheme,
    );

    // 5. 实例 size 选择组件规格尺寸。
    const tapTargetSize = MaterialTapTargetSize.shrinkWrap;
    final sizeStyle = _resolveSize(
      size: size,
      hasIcon: icon != null,
      hasChild: hasChild,
      effectiveShape: shape,
      tapTargetSize: tapTargetSize,
      theme: tTheme,
      buttonTheme: Theme.of(context).extension<TButtonThemeData>(),
    );

    // 5.5 textStyle 在各主题层合并完成后解析，保留其 stateful 字体字段，
    // 再以组件 size 规格锁定字号、行高与字重。
    final metrics = sizeMetrics(size, tTheme);

    // 合并 Token 默认样式与实例结构选择。
    var resolved = _overrideWith(tokenShapeStyle, colorStyle);
    if (shape != TButtonShape.rectangle) {
      resolved = _overrideWith(resolved, selectedShapeStyle);
    }
    resolved = _overrideWith(resolved, sizeStyle);
    final themedTextStyle = resolved.textStyle;
    final tokenTextStyle = TextStyle(
      fontSize: metrics.fontSize,
      height: metrics.fontHeight,
      fontWeight: metrics.fontWeight,
      fontFamily: tTheme.fontFamily?.flutterFontFamily,
      fontFamilyFallback: tTheme.fontFamily?.flutterFontFamilyFallback,
    );
    final textStyleStyle = ButtonStyle(
      textStyle: WidgetStateProperty.resolveWith((states) {
        return tokenTextStyle
            .merge(themedTextStyle?.resolve(states))
            .copyWith(
              fontSize: metrics.fontSize,
              height: metrics.fontHeight,
              fontWeight: metrics.fontWeight,
            );
      }),
    );
    resolved = _overrideWith(resolved, textStyleStyle);

    // 渐变存在时强制背景 null（触发 MaterialType.transparency），阻止 M3 默认样式污染渐变效果。
    if (hasGradient) {
      resolved = _overrideWith(
        resolved,
        const ButtonStyle(
          // 设为 null 而非 Colors.transparent，确保 ButtonStyleButton 使用 MaterialType.transparency
          backgroundColor: WidgetStatePropertyAll<Color?>(null),
          surfaceTintColor: WidgetStatePropertyAll<Color>(Colors.transparent),
          shadowColor: WidgetStatePropertyAll<Color>(Colors.transparent),
        ),
      );
    }

    if (instanceStyle != null) {
      resolved = _overrideWith(resolved, instanceStyle, stateFallback: true);
    }

    // TD 尺寸不参与 Material 密度调整，包括实例显式密度覆盖。
    resolved = resolved.copyWith(visualDensity: VisualDensity.standard);

    // Resolve missing feedback states from the final TD foreground/background.
    // Non-null instance values (including transparent) remain authoritative.
    final foreground = resolved.foregroundColor;
    final background = resolved.backgroundColor;
    final hasPressedBackground =
        background?.resolve(const <WidgetState>{WidgetState.pressed}) !=
        background?.resolve(const <WidgetState>{});
    resolved = _overrideWith(
      ButtonStyle(
        overlayColor: _interactionOverlay(
          foreground,
          fallbackColor: tTheme.textColorPrimary,
          includePressed: !hasPressedBackground,
        ),
      ),
      resolved,
      stateFallback: true,
    );

    final configuredTextStyle = resolved.textStyle;
    return resolved.copyWith(
      textStyle: WidgetStateProperty.resolveWith(
        (states) => TTextResolve.resolve(
          context: context,
          style: tokenTextStyle.merge(configuredTextStyle?.resolve(states)),
        ),
      ),
    );
  }

  /// 使用 [overrideStyle] 覆盖 [base] 中同名字段。
  static ButtonStyle _overrideWith(
    ButtonStyle base,
    ButtonStyle overrideStyle, {
    bool stateFallback = false,
  }) {
    return stateFallback
        ? TInternalMaterialTheme.mergeButtonStyle(base, overrideStyle)
        : overrideStyle.merge(base);
  }

  /// 根据 variant + colorPreset 生成颜色 ButtonStyle
  static ButtonStyle _resolveColors({
    required BuildContext context,
    required TButtonVariant variant,
    required TButtonColorPreset colorPreset,
  }) {
    final scheme = colorPreset;

    switch (variant) {
      case TButtonVariant.fill:
        return _resolveFillColors(context, scheme);
      case TButtonVariant.outline:
        return _resolveOutlineColors(context, scheme);
      case TButtonVariant.text:
        return _resolveTextColors(context, scheme);
      case TButtonVariant.ghost:
        return _resolveGhostColors(context, scheme);
    }
  }

  /// fill 变体颜色
  static ButtonStyle _resolveFillColors(
    BuildContext context,
    TButtonColorPreset scheme,
  ) {
    final tTheme = context.tTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Color bg;
    Color fg;

    switch (scheme) {
      case TButtonColorPreset.primary:
        bg = tTheme.brandColor;
        fg = tTheme.textColorOnBrand;
      case TButtonColorPreset.danger:
        bg = tTheme.errorColor;
        fg = _onFillColor(bg, tTheme);
      case TButtonColorPreset.light:
        bg = tTheme.brandColorLight;
        fg = tTheme.brandColor;
      case TButtonColorPreset.defaultTheme:
        bg = tTheme.bgColorComponent;
        fg = tTheme.textColorPrimary;
    }

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return _disabledBackgroundColor(scheme, tTheme);
        }
        if (states.contains(WidgetState.pressed)) {
          return _pressedBackgroundColor(scheme, tTheme);
        }
        return bg;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return _disabledFillForegroundColor(scheme, tTheme, isDark: isDark);
        }
        return fg;
      }),
      surfaceTintColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      shadowColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      elevation: const WidgetStatePropertyAll<double>(0),
    );
  }

  /// outline 变体颜色
  static ButtonStyle _resolveOutlineColors(
    BuildContext context,
    TButtonColorPreset scheme,
  ) {
    final tTheme = context.tTheme;
    late final Color borderColor;
    Color fg;

    switch (scheme) {
      case TButtonColorPreset.primary:
        borderColor = tTheme.brandColor;
        fg = tTheme.brandColor;
      case TButtonColorPreset.danger:
        borderColor = tTheme.errorColor;
        fg = tTheme.errorColor;
      case TButtonColorPreset.light:
        borderColor = tTheme.brandColor;
        fg = tTheme.brandColor;
      case TButtonColorPreset.defaultTheme:
        borderColor = tTheme.componentBorder;
        fg = tTheme.textColorPrimary;
    }

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return scheme == TButtonColorPreset.primary
              ? Colors.transparent
              : tTheme.bgColorContainer;
        }
        if (states.contains(WidgetState.pressed)) {
          return scheme == TButtonColorPreset.light
              ? tTheme.brandColorLightActive
              : tTheme.bgColorContainerActive;
        }
        return scheme == TButtonColorPreset.light
            ? tTheme.brandColorLight
            : tTheme.bgColorContainer;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return switch (scheme) {
            TButtonColorPreset.defaultTheme => tTheme.componentBorder,
            TButtonColorPreset.primary ||
            TButtonColorPreset.light => tTheme.brandColorDisabled,
            TButtonColorPreset.danger => tTheme.errorColorDisabled,
          };
        }
        if (states.contains(WidgetState.pressed)) {
          return switch (scheme) {
            TButtonColorPreset.primary ||
            TButtonColorPreset.light => tTheme.brandColorActive,
            TButtonColorPreset.danger => tTheme.errorColorActive,
            TButtonColorPreset.defaultTheme => fg,
          };
        }
        return fg;
      }),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return BorderSide(
            color: switch (scheme) {
              TButtonColorPreset.defaultTheme => tTheme.componentBorder,
              TButtonColorPreset.primary ||
              TButtonColorPreset.light => tTheme.brandColorDisabled,
              TButtonColorPreset.danger => tTheme.errorColorDisabled,
            },
            width: 1,
          );
        }
        if (states.contains(WidgetState.pressed)) {
          return BorderSide(
            color: switch (scheme) {
              TButtonColorPreset.defaultTheme => borderColor,
              TButtonColorPreset.primary ||
              TButtonColorPreset.light => tTheme.brandColorActive,
              TButtonColorPreset.danger => tTheme.errorColorActive,
            },
            width: 1,
          );
        }
        return BorderSide(color: borderColor, width: 1);
      }),
      surfaceTintColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      shadowColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      elevation: const WidgetStatePropertyAll<double>(0),
    );
  }

  /// text 变体颜色
  static ButtonStyle _resolveTextColors(
    BuildContext context,
    TButtonColorPreset scheme,
  ) {
    final tTheme = context.tTheme;
    Color fg;

    switch (scheme) {
      case TButtonColorPreset.primary:
        fg = tTheme.brandColor;
      case TButtonColorPreset.danger:
        fg = tTheme.errorColor;
      case TButtonColorPreset.light:
        fg = tTheme.brandColor;
      case TButtonColorPreset.defaultTheme:
        fg = tTheme.textColorPrimary;
    }

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return tTheme.bgColorContainerActive;
        }
        return Colors.transparent;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return _disabledNonFillForegroundColor(scheme, tTheme);
        }
        return fg;
      }),
      surfaceTintColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      shadowColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      elevation: const WidgetStatePropertyAll<double>(0),
    );
  }

  /// ghost 变体颜色
  static ButtonStyle _resolveGhostColors(
    BuildContext context,
    TButtonColorPreset scheme,
  ) {
    final tTheme = context.tTheme;
    Color fg;

    switch (scheme) {
      case TButtonColorPreset.primary:
        fg = tTheme.brandColor;
      case TButtonColorPreset.danger:
        fg = tTheme.errorColor;
      case TButtonColorPreset.light:
        fg = tTheme.brandColor;
      case TButtonColorPreset.defaultTheme:
        fg = tTheme.textColorAnti;
    }

    return ButtonStyle(
      backgroundColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return tTheme.fontWhite4;
        }
        return fg;
      }),
      side: WidgetStateProperty.resolveWith((states) {
        final color = states.contains(WidgetState.disabled)
            ? tTheme.fontWhite4
            : fg;
        return BorderSide(color: color, width: 1);
      }),
      surfaceTintColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      shadowColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      elevation: const WidgetStatePropertyAll<double>(0),
    );
  }

  /// 将内部 shape 枚举展开为 [ButtonStyle.shape]
  static ButtonStyle _resolveShape({
    required TButtonShape effectiveShape,
    required TThemeData tTheme,
  }) {
    final shape = switch (effectiveShape) {
      TButtonShape.rectangle => RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(tTheme.radiusDefault)),
      ),
      TButtonShape.square => RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(tTheme.radiusDefault)),
      ),
      TButtonShape.round => RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(tTheme.radiusRound)),
      ),
      TButtonShape.circle => const CircleBorder(),
    };
    return ButtonStyle(shape: WidgetStatePropertyAll<OutlinedBorder>(shape));
  }

  /// 根据 size + shape 推导 minimumSize 和 padding
  static ButtonStyle _resolveSize({
    required TButtonSize size,
    required bool hasIcon,
    required bool hasChild,
    required TButtonShape effectiveShape,
    required MaterialTapTargetSize tapTargetSize,
    required TThemeData theme,
    TButtonThemeData? buttonTheme,
  }) {
    final isSquareOrCircle =
        effectiveShape == TButtonShape.square ||
        effectiveShape == TButtonShape.circle;
    // square/circle 纯 icon 按钮：等宽高 + 等边 padding
    final onlyIcon = hasIcon && !hasChild;

    final metrics = sizeMetrics(size, theme, buttonTheme: buttonTheme);
    final paddingValue = onlyIcon
        ? metrics.iconOnlyPadding
        : metrics.horizontalPadding;

    final minHeight = metrics.height;
    final fixedIconShape = isSquareOrCircle && onlyIcon;

    // padding：纵向按 size，横向按内容
    final padV = fixedIconShape ? paddingValue : metrics.verticalPadding;

    return ButtonStyle(
      maximumSize: const WidgetStatePropertyAll(Size.infinite),
      alignment: Alignment.center,
      animationDuration: kThemeChangeDuration,
      minimumSize: WidgetStatePropertyAll<Size>(
        Size(fixedIconShape ? metrics.height : 0, minHeight),
      ),
      tapTargetSize: tapTargetSize,
      padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: paddingValue, vertical: padV),
      ),
      iconSize: WidgetStatePropertyAll<double>(metrics.iconSize),
    );
  }

  /// 返回普通与渐变按钮共用的 TDesign 尺寸规格。
  static TButtonSizeMetrics sizeMetrics(
    TButtonSize size,
    TThemeData? theme, {
    TButtonThemeData? buttonTheme,
  }) {
    final token = theme ?? TThemeData.defaultData();
    final font = switch (size) {
      TButtonSize.large || TButtonSize.medium => token.fontMarkLarge,
      TButtonSize.small || TButtonSize.extraSmall => token.fontMarkMedium,
    };
    final height = switch (size) {
      TButtonSize.large => token.size13,
      TButtonSize.medium => token.size12,
      TButtonSize.small => token.size10,
      TButtonSize.extraSmall => token.size9,
    };
    final horizontalPadding = switch (size) {
      TButtonSize.large => token.size7,
      TButtonSize.medium => token.size6,
      TButtonSize.small => token.size5,
      TButtonSize.extraSmall => token.size4,
    };
    final iconSize = switch (size) {
      TButtonSize.large => token.size8,
      TButtonSize.medium => token.size7,
      TButtonSize.small || TButtonSize.extraSmall => 18.0,
    };
    final effectiveIconSize =
        (buttonTheme?.resolveIconSize(size, iconSize) ?? iconSize).clamp(
          0.0,
          double.infinity,
        );
    final fontSize =
        font?.size ??
        (size == TButtonSize.large || size == TButtonSize.medium ? 16.0 : 14.0);
    final fontHeight = font?.height ?? (fontSize == 16 ? 1.5 : 22 / 14);
    return TButtonSizeMetrics(
      height: height,
      horizontalPadding: horizontalPadding,
      verticalPadding: ((height - fontSize * fontHeight) / 2).clamp(
        0,
        double.infinity,
      ),
      iconOnlyPadding: ((height - effectiveIconSize) / 2).clamp(
        0,
        double.infinity,
      ),
      iconSize: effectiveIconSize,
      fontSize: fontSize,
      fontHeight: fontHeight,
      fontWeight: font?.fontWeight ?? FontWeight.w600,
    );
  }

  static Color _disabledBackgroundColor(
    TButtonColorPreset scheme,
    TThemeData tTheme,
  ) {
    return switch (scheme) {
      TButtonColorPreset.primary => tTheme.brandColorDisabled,
      TButtonColorPreset.danger => tTheme.errorColorDisabled,
      TButtonColorPreset.light => tTheme.brandColorLight,
      TButtonColorPreset.defaultTheme => tTheme.bgColorComponentDisabled,
    };
  }

  static Color _disabledFillForegroundColor(
    TButtonColorPreset scheme,
    TThemeData tTheme, {
    required bool isDark,
  }) {
    return switch (scheme) {
      TButtonColorPreset.primary =>
        isDark ? tTheme.fontWhite4 : tTheme.textColorAnti,
      TButtonColorPreset.light => tTheme.brandColorDisabled,
      TButtonColorPreset.danger ||
      TButtonColorPreset.defaultTheme => tTheme.textColorDisabled,
    };
  }

  static Color _disabledNonFillForegroundColor(
    TButtonColorPreset scheme,
    TThemeData tTheme,
  ) {
    return switch (scheme) {
      TButtonColorPreset.primary ||
      TButtonColorPreset.light => tTheme.brandColorDisabled,
      TButtonColorPreset.danger ||
      TButtonColorPreset.defaultTheme => tTheme.textColorDisabled,
    };
  }

  static Color _pressedBackgroundColor(
    TButtonColorPreset scheme,
    TThemeData tTheme,
  ) {
    return switch (scheme) {
      TButtonColorPreset.primary => tTheme.brandColorActive,
      TButtonColorPreset.danger => tTheme.errorColorActive,
      TButtonColorPreset.light => tTheme.brandColorFocus,
      TButtonColorPreset.defaultTheme => tTheme.bgColorComponent,
    };
  }

  /// 默认 Flutter 交互状态层。
  ///
  /// 按压/聚焦使用 12% 前景色，悬浮使用 8%；禁用和静止状态不绘制。
  static WidgetStateProperty<Color> _interactionOverlay(
    WidgetStateProperty<Color?>? foreground, {
    required Color fallbackColor,
    required bool includePressed,
  }) {
    return WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return Colors.transparent;
      }
      final color = foreground?.resolve(states) ?? fallbackColor;
      if (states.contains(WidgetState.pressed)) {
        return includePressed
            ? color.withValues(alpha: 0.12)
            : Colors.transparent;
      }
      if (states.contains(WidgetState.focused)) {
        return color.withValues(alpha: 0.12);
      }
      if (states.contains(WidgetState.hovered)) {
        return color.withValues(alpha: 0.08);
      }
      return Colors.transparent;
    });
  }
}

/// Button 内部尺寸规格，不从包入口导出。
class TButtonSizeMetrics {
  const TButtonSizeMetrics({
    required this.height,
    required this.horizontalPadding,
    required this.verticalPadding,
    required this.iconOnlyPadding,
    required this.iconSize,
    required this.fontSize,
    required this.fontHeight,
    required this.fontWeight,
  });

  final double height;
  final double horizontalPadding;
  final double verticalPadding;
  final double iconOnlyPadding;
  final double iconSize;
  final double fontSize;
  final double fontHeight;
  final FontWeight fontWeight;
}
