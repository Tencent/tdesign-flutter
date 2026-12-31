import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tdesign_flutter_icons/tdesign_flutter_icons.dart';

import '../../theme/t_colors.dart';
import '../../theme/t_fonts.dart';
import '../../theme/t_internal_material.dart';
import '../../theme/t_overlay_themes.dart';
import '../../theme/t_radius.dart';
import '../../theme/t_sizes.dart';
import '../../theme/t_theme.dart';
import '../../util/context_extension.dart';
import '../loading/t_circle_indicator.dart';
import '../text/t_text_style_scope.dart';
import '../text/t_text_styled.dart';
import 't_toast_theme_data.dart';

/// Toast 文案排列方向
enum IconTextDirection {
  /// 横向
  horizontal,

  /// 竖向
  vertical,
}

/// Toast 展示位置
enum TToastPlacement {
  /// 顶部（中心距 Overlay 顶部 25%，水平居中）
  top,

  /// 中间（中心距 Overlay 顶部 45%）
  middle,

  /// 底部（中心距 Overlay 顶部 75%，水平居中）
  bottom,
}

/// 蒙层行为配置
///
/// 统一收敛 Toast 展示期间遮罩层的各项行为：
/// - [showOverlay]：是否显示可见半透明蒙层（与 [preventScrollThrough] 解耦，
///   `true` 时展示半透明黑色蒙层遮住背景）；
/// - [color] / [opacity]：蒙层颜色与透明度，`color` 为 null 时由
///   `Colors.black.withValues(alpha: opacity)` 派生黑色蒙层；
/// - [preventScrollThrough]：是否禁止背景点击和滚动（与蒙层是否可见解耦，
///   `true` 时展示期间阻止背景点击、触控滑动和鼠标滚轮；Toast 内容自身仍可交互）。
class TOverlayConfig {
  /// 是否显示可见半透明蒙层（默认 false）。
  final bool showOverlay;

  /// 蒙层颜色；为 null 时由 [opacity] 派生黑色蒙层。
  final Color? color;

  /// 蒙层透明度（0~1，默认 0.2）。
  final double opacity;

  /// 是否禁止背景点击和滚动（默认 false）。
  final bool preventScrollThrough;

  const TOverlayConfig({
    this.showOverlay = false,
    this.color,
    this.opacity = 0.2,
    this.preventScrollThrough = false,
  });
}

/// Toast实例管理类
class _ToastInstance {
  final OverlayEntry overlayEntry;
  final OverlayEntry lifecycleEntry;
  final Timer? timer;
  Timer? disposeTimer;
  bool showing = true;
  bool removed = false;

  _ToastInstance({
    required this.overlayEntry,
    required this.lifecycleEntry,
    this.timer,
  });

  VoidCallback? entryListener;

  void _removeEntry() {
    if (removed) {
      return;
    }
    final listener = entryListener;
    if (listener != null) {
      lifecycleEntry.removeListener(listener);
    }
    overlayEntry.remove();
    overlayEntry.dispose();
    lifecycleEntry.remove();
    lifecycleEntry.dispose();
    removed = true;
  }

  void cancel() {
    timer?.cancel();
    disposeTimer?.cancel();
    _removeEntry();
    showing = false;
  }

  void scheduleDispose(String toastId) {
    disposeTimer?.cancel();
    disposeTimer = Timer(const Duration(milliseconds: 200), () {
      _removeEntry();
      TToast._toastInstances.remove(toastId);
    });
  }
}

class TToast {
  static final Map<String, _ToastInstance> _toastInstances = {};

  /// 未指定 toastId 时的固定匿名实例 ID：后一次展示替换前一次，
  /// 避免重复点击叠加多个 Toast（半透明背景叠加会不断变深）。
  static const String _anonymousToastId = 'toast_anonymous';

  /// 普通文本Toast
  ///
  /// ## 返回值
  /// 本次 Toast 的标识，可传给 [dismissToast]；未传 toastId 时使用共享匿名标识并复用匿名提示。
  static String showText(
    /// 提示文案；为 null 时只展示自定义内容。
    String? text, {

    /// 用于查找 Overlay 的上下文。
    required BuildContext context,

    /// 自动关闭时长，默认 2000ms；零或负时长不自动关闭，请调用 dismissToast 或 dismissAll。
    Duration duration = const Duration(milliseconds: 2000),

    /// 文案最大行数。
    int? maxLines,

    /// Toast 内容约束。
    BoxConstraints? constraints,

    /// 蒙层行为配置（可见遮罩、拦截点击等）。
    TOverlayConfig? overlay,

    /// Toast 展示位置。
    TToastPlacement placement = TToastPlacement.middle,

    /// 自定义文案内容；传入后优先展示。
    ///
    /// Text/TText 子树接入 Toast 默认字体和颜色，布局包装不切断传递。
    /// 显式样式及内部更近的 TD 文字主题优先；自定义内容自行控制换行和布局。
    Widget? customWidget,

    /// Toast 背景色。
    Color? backgroundColor,

    /// Toast 文案样式。
    TextStyle? textStyle,

    /// Toast 最大宽度；未设置时读取 [TToastThemeData.maxWidth]。
    double? maxWidth,

    /// 指定实例 ID；不传时共用固定匿名 ID toast_anonymous，后一次展示替换前一次。
    String? toastId,
  }) {
    final id = toastId ?? _anonymousToastId;
    _showOverlay(
      _TTextToast(
        text: text,
        maxLines: maxLines,
        constraints: constraints,
        customWidget: customWidget,
        config: TToastThemeData(
          backgroundColor: backgroundColor,
          maxWidth: maxWidth,
          textStyle: textStyle,
        ),
      ),
      context: context,
      duration: duration,
      overlay: overlay,
      placement: placement,
      toastId: id,
    );
    return id;
  }

  /// 带图标的Toast
  ///
  /// ## 返回值
  /// 本次 Toast 的标识，可传给 [dismissToast]；未传 toastId 时使用共享匿名标识并复用匿名提示。
  static String showIconText(
    /// 提示文案。
    String? text, {

    /// 左侧或上方图标。
    IconData? icon,

    /// 图标与文案排列方向。
    IconTextDirection direction = IconTextDirection.horizontal,

    /// 用于查找 Overlay 的上下文。
    required BuildContext context,

    /// 自动关闭时长，默认 2000ms；零或负时长不自动关闭，请调用 dismissToast 或 dismissAll。
    Duration duration = const Duration(milliseconds: 2000),

    /// 蒙层行为配置（可见遮罩、拦截点击等）。
    TOverlayConfig? overlay,

    /// Toast 展示位置。
    TToastPlacement placement = TToastPlacement.middle,

    /// Toast 背景色。
    Color? backgroundColor,

    /// 文案最大行数，默认 1 行。
    int? maxLines,

    /// Toast 文案样式。
    TextStyle? textStyle,

    /// 图标尺寸。
    double? iconSize,

    /// 图标颜色。
    Color? iconColor,

    /// Toast 最大宽度；未设置时读取 [TToastThemeData.maxWidth]。
    double? maxWidth,

    /// 指定实例 ID；不传时共用固定匿名 ID toast_anonymous，后一次展示替换前一次。
    String? toastId,
  }) {
    final id = toastId ?? _anonymousToastId;
    _showOverlay(
      _TIconTextToast(
        text: text,
        iconData: icon,
        iconTextDirection: direction,
        maxLines: maxLines,
        config: TToastThemeData(
          backgroundColor: backgroundColor,
          maxWidth: maxWidth,
          textStyle: textStyle,
          iconSize: iconSize,
          iconColor: iconColor,
        ),
      ),
      context: context,
      duration: duration,
      overlay: overlay,
      placement: placement,
      toastId: id,
    );
    return id;
  }

  /// 成功提示Toast
  ///
  /// ## 返回值
  /// 本次 Toast 的标识，可传给 [dismissToast]；未传 toastId 时使用共享匿名标识并复用匿名提示。
  static String showSuccess(
    /// 提示文案。
    String? text, {

    /// 图标与文案排列方向。
    IconTextDirection direction = IconTextDirection.horizontal,

    /// 用于查找 Overlay 的上下文。
    required BuildContext context,

    /// 自动关闭时长，默认 2000ms；零或负时长不自动关闭，请调用 dismissToast 或 dismissAll。
    Duration duration = const Duration(milliseconds: 2000),

    /// 蒙层行为配置（可见遮罩、拦截点击等）。
    TOverlayConfig? overlay,

    /// Toast 展示位置。
    TToastPlacement placement = TToastPlacement.middle,

    /// Toast 背景色。
    Color? backgroundColor,

    /// 文案最大行数，默认 1 行。
    int? maxLines,

    /// Toast 文案样式。
    TextStyle? textStyle,

    /// 图标尺寸。
    double? iconSize,

    /// 图标颜色。
    Color? iconColor,

    /// Toast 最大宽度；未设置时读取 [TToastThemeData.maxWidth]。
    double? maxWidth,

    /// 指定实例 ID；不传时共用固定匿名 ID toast_anonymous，后一次展示替换前一次。
    String? toastId,
  }) {
    return showIconText(
      text,
      icon: TIcons.check_circle,
      direction: direction,
      context: context,
      duration: duration,
      overlay: overlay,
      placement: placement,
      backgroundColor: backgroundColor,
      maxLines: maxLines,
      maxWidth: maxWidth,
      textStyle: textStyle,
      iconSize: iconSize,
      iconColor: iconColor,
      toastId: toastId,
    );
  }

  /// 警告Toast
  ///
  /// ## 返回值
  /// 本次 Toast 的标识，可传给 [dismissToast]；未传 toastId 时使用共享匿名标识并复用匿名提示。
  static String showWarning(
    /// 提示文案。
    String? text, {

    /// 图标与文案排列方向。
    IconTextDirection direction = IconTextDirection.horizontal,

    /// 用于查找 Overlay 的上下文。
    required BuildContext context,

    /// 自动关闭时长，默认 2000ms；零或负时长不自动关闭，请调用 dismissToast 或 dismissAll。
    Duration duration = const Duration(milliseconds: 2000),

    /// 蒙层行为配置（可见遮罩、拦截点击等）。
    TOverlayConfig? overlay,

    /// Toast 展示位置。
    TToastPlacement placement = TToastPlacement.middle,

    /// Toast 背景色。
    Color? backgroundColor,

    /// 文案最大行数，默认 1 行。
    int? maxLines,

    /// Toast 文案样式。
    TextStyle? textStyle,

    /// 图标尺寸。
    double? iconSize,

    /// 图标颜色。
    Color? iconColor,

    /// Toast 最大宽度；未设置时读取 [TToastThemeData.maxWidth]。
    double? maxWidth,

    /// 指定实例 ID；不传时共用固定匿名 ID toast_anonymous，后一次展示替换前一次。
    String? toastId,
  }) {
    return showIconText(
      text,
      icon: TIcons.error_circle,
      direction: direction,
      context: context,
      duration: duration,
      overlay: overlay,
      placement: placement,
      backgroundColor: backgroundColor,
      maxLines: maxLines,
      maxWidth: maxWidth,
      textStyle: textStyle,
      iconSize: iconSize,
      iconColor: iconColor,
      toastId: toastId,
    );
  }

  /// 失败提示Toast
  ///
  /// ## 返回值
  /// 本次 Toast 的标识，可传给 [dismissToast]；未传 toastId 时使用共享匿名标识并复用匿名提示。
  static String showFail(
    /// 提示文案。
    String? text, {

    /// 图标与文案排列方向。
    IconTextDirection direction = IconTextDirection.horizontal,

    /// 用于查找 Overlay 的上下文。
    required BuildContext context,

    /// 自动关闭时长，默认 2000ms；零或负时长不自动关闭，请调用 dismissToast 或 dismissAll。
    Duration duration = const Duration(milliseconds: 2000),

    /// 蒙层行为配置（可见遮罩、拦截点击等）。
    TOverlayConfig? overlay,

    /// Toast 展示位置。
    TToastPlacement placement = TToastPlacement.middle,

    /// Toast 背景色。
    Color? backgroundColor,

    /// 文案最大行数，默认 1 行。
    int? maxLines,

    /// Toast 文案样式。
    TextStyle? textStyle,

    /// 图标尺寸。
    double? iconSize,

    /// 图标颜色。
    Color? iconColor,

    /// Toast 最大宽度；未设置时读取 [TToastThemeData.maxWidth]。
    double? maxWidth,

    /// 指定实例 ID；不传时共用固定匿名 ID toast_anonymous，后一次展示替换前一次。
    String? toastId,
  }) {
    return showIconText(
      text,
      icon: TIcons.close_circle,
      direction: direction,
      context: context,
      duration: duration,
      overlay: overlay,
      placement: placement,
      backgroundColor: backgroundColor,
      maxLines: maxLines,
      maxWidth: maxWidth,
      textStyle: textStyle,
      iconSize: iconSize,
      iconColor: iconColor,
      toastId: toastId,
    );
  }

  /// 带文案的加载Toast
  ///
  /// ## 返回值
  /// 本次 Toast 的标识，可传给 [dismissToast]；未传 toastId 时使用共享匿名标识并复用匿名提示。
  static String showLoading({
    /// 用于查找 Overlay 的上下文。
    required BuildContext context,

    /// 加载提示文案。
    String? text,

    /// 自动关闭时长，默认 2000ms；零或负时长不自动关闭，请调用 dismissToast 或 dismissAll。
    Duration duration = const Duration(milliseconds: 2000),

    /// 蒙层行为配置（可见遮罩、拦截点击等）。
    TOverlayConfig? overlay,

    /// Toast 展示位置。
    TToastPlacement placement = TToastPlacement.middle,

    /// 自定义加载文案区域；传入后替换 text 对应内容，加载指示器仍显示。
    ///
    /// Text/TText 子树接入加载文案默认字体和颜色，布局包装不切断传递。
    /// 显式样式及内部更近的 TD 文字主题优先；不强加内置文案的单行限制。
    Widget? customWidget,

    /// Toast 背景色。
    Color? backgroundColor,

    /// Toast 文案样式。
    TextStyle? textStyle,

    /// 加载图标尺寸。
    double? iconSize,

    /// 加载图标颜色。
    Color? iconColor,

    /// Toast 最大宽度；未设置时读取 [TToastThemeData.maxWidth]。
    double? maxWidth,

    /// 指定实例 ID；不传时共用固定匿名 ID toast_anonymous，后一次展示替换前一次。
    String? toastId,
  }) {
    final id = toastId ?? _anonymousToastId;
    _showOverlay(
      _TToastLoading(
        text: text,
        customWidget: customWidget,
        config: TToastThemeData(
          backgroundColor: backgroundColor,
          maxWidth: maxWidth,
          textStyle: textStyle,
          iconSize: iconSize,
          iconColor: iconColor,
        ),
      ),
      context: context,
      duration: duration,
      overlay: overlay,
      placement: placement,
      toastId: id,
    );
    return id;
  }

  /// 不带文案的加载Toast
  ///
  /// ## 返回值
  /// 本次 Toast 的标识，可传给 [dismissToast]；未传 toastId 时使用共享匿名标识并复用匿名提示。
  static String showLoadingWithoutText({
    /// 用于查找 Overlay 的上下文。
    required BuildContext context,

    /// 自动关闭时长，默认 2000ms；零或负时长不自动关闭，请调用 dismissToast 或 dismissAll。
    Duration duration = const Duration(milliseconds: 2000),

    /// 蒙层行为配置（可见遮罩、拦截点击等）。
    TOverlayConfig? overlay,

    /// Toast 展示位置。
    TToastPlacement placement = TToastPlacement.middle,

    /// Toast 背景色。
    Color? backgroundColor,

    /// 加载图标尺寸。
    double? iconSize,

    /// 加载图标颜色。
    Color? iconColor,

    /// Toast 最大宽度；未设置时读取 [TToastThemeData.maxWidth]。
    double? maxWidth,

    /// 指定实例 ID；不传时共用固定匿名 ID toast_anonymous，后一次展示替换前一次。
    String? toastId,
  }) {
    final id = toastId ?? _anonymousToastId;
    _showOverlay(
      _TToastLoadingWithoutText(
        config: TToastThemeData(
          backgroundColor: backgroundColor,
          maxWidth: maxWidth,
          iconSize: iconSize,
          iconColor: iconColor,
        ),
      ),
      context: context,
      duration: duration,
      overlay: overlay,
      placement: placement,
      toastId: id,
    );
    return id;
  }

  /// 关闭指定的Toast
  static void dismissToast(
    /// 要关闭的 Toast 实例 ID。
    String toastId,
  ) {
    final instance = _toastInstances[toastId];
    if (instance != null) {
      instance.cancel();
      _toastInstances.remove(toastId);
    }
  }

  /// 关闭所有Toast
  static void dismissAll() {
    for (final instance in _toastInstances.values) {
      instance.cancel();
    }
    _toastInstances.clear();
  }

  static void _showOverlay(
    Widget widget, {
    required BuildContext context,
    Duration duration = const Duration(milliseconds: 2000),
    TOverlayConfig? overlay,
    TToastPlacement placement = TToastPlacement.middle,
    required String toastId,
  }) {
    // 不同 ID 的 Toast 可以并存；同 ID 采用替换语义。
    _toastInstances.remove(toastId)?.cancel();
    final overlayState = Overlay.maybeOf(context);
    if (overlayState == null) {
      debugPrint('warn: TToast requires an Overlay ancestor.');
      return;
    }
    final captured = TOverlayThemes.capture(
      from: context,
      to: overlayState.context,
    );

    final cfg = overlay ?? const TOverlayConfig();
    // 背景点击和滚动的阻断统一由 TOverlayConfig.preventScrollThrough 决定。
    final blockBackground = cfg.preventScrollThrough;
    final showMask = cfg.showOverlay;
    final maskColor = showMask
        ? (cfg.color ?? Colors.black.withValues(alpha: cfg.opacity))
        : Colors.transparent;
    final positionedToast = CustomSingleChildLayout(
      delegate: _ToastPlacementDelegate(placement),
      child: widget,
    );

    OverlayEntry overlayEntry;
    if (blockBackground || showMask) {
      overlayEntry = OverlayEntry(
        builder: (BuildContext context) => captured.wrap(
          context,
          Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: !blockBackground,
                  child: Container(color: maskColor),
                ),
              ),
              positionedToast,
            ],
          ),
        ),
      );
    } else {
      overlayEntry = OverlayEntry(
        builder: (BuildContext context) =>
            captured.wrap(context, positionedToast),
      );
    }

    // An inert entry observes the owner even when an opaque Entry hides content.
    // Keep the content Entry's existing State, layout and interaction behavior.
    final lifecycleEntry = OverlayEntry(
      maintainState: true,
      builder: (_) => const SizedBox.shrink(),
    );
    overlayState.insertAll([lifecycleEntry, overlayEntry]);

    Timer? timer;

    if (duration > Duration.zero) {
      timer = Timer(duration, () {
        final instance = _toastInstances[toastId];
        if (instance != null && instance.showing) {
          instance.showing = false;
          overlayEntry.markNeedsBuild();
          instance.scheduleDispose(toastId);
        }
      });
    }

    final instance = _ToastInstance(
      overlayEntry: overlayEntry,
      lifecycleEntry: lifecycleEntry,
      timer: timer,
    );
    _toastInstances[toastId] = instance;
    void releaseUnmounted() {
      // Entry 卸载通知发生时祖先 Overlay 可能尚未完成 unmount；
      // 等本轮卸载完成后再判断 owner，并避开 ChangeNotifier 通知栈。
      scheduleMicrotask(() {
        if (overlayState.mounted || instance.removed) {
          return;
        }
        if (identical(_toastInstances[toastId], instance)) {
          _toastInstances.remove(toastId);
        }
        instance.cancel();
      });
    }

    instance.entryListener = releaseUnmounted;
    lifecycleEntry.addListener(releaseUnmounted);
    WidgetsBinding.instance.addPostFrameCallback((_) => releaseUnmounted());
  }
}

/// 以 Toast 中心定位，百分比相对 Overlay 全高而非剩余空间。
class _ToastPlacementDelegate extends SingleChildLayoutDelegate {
  const _ToastPlacementDelegate(this.placement);

  final TToastPlacement placement;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final fraction = switch (placement) {
      TToastPlacement.top => 0.25,
      TToastPlacement.middle => 0.45,
      TToastPlacement.bottom => 0.75,
    };
    // Preserve the preferred center until the bubble reaches an Overlay edge.
    final top = (size.height * fraction - childSize.height / 2)
        .clamp(0.0, math.max(0.0, size.height - childSize.height))
        .toDouble();
    return Offset((size.width - childSize.width) / 2, top);
  }

  @override
  bool shouldRelayout(_ToastPlacementDelegate oldDelegate) =>
      placement != oldDelegate.placement;
}

class _TIconTextToast extends StatelessWidget {
  final String? text;
  final IconData? iconData;
  final IconTextDirection iconTextDirection;
  final int? maxLines;
  final TToastThemeData config;

  const _TIconTextToast({
    this.text,
    this.iconData,
    this.iconTextDirection = IconTextDirection.horizontal,
    this.maxLines,
    required this.config,
  });

  static final _hardBreak = RegExp(r'[\r\n\u2028\u2029]');

  Widget _buildText(BuildContext context, TToastThemeData toastTheme) {
    final theme = context.tTheme;
    final message = text ?? '';
    TTextStyled label(String value, {String? semanticsLabel}) => TTextStyled(
      value,
      font: toastTheme.textStyle == null ? theme.fontBodyMedium : null,
      style: toastTheme.textStyle,
      maxLines: maxLines ?? 1,
      overflow: TextOverflow.ellipsis,
      textColor: toastTheme.textStyle?.color ?? theme.textColorAnti,
      semanticsLabel: semanticsLabel,
    );

    final original = label(message);
    if ((maxLines ?? 1) <= 1 || !_hardBreak.hasMatch(message)) {
      return original;
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final end = _lastHardBreakBeforeOverflow(
          context,
          original.getRawText(context: context),
          constraints.maxWidth,
        );
        if (end == null) {
          return original;
        }
        final prefix = message.substring(0, end.start);
        final lastLine = message.substring(end.start, end.end).trimRight();
        return label('$prefix$lastLine…', semanticsLabel: message);
      },
    );
  }

  static TextRange? _lastHardBreakBeforeOverflow(
    BuildContext context,
    Text label,
    double width,
  ) {
    final inherited = DefaultTextStyle.of(context);
    final style = MediaQuery.boldTextOf(context)
        ? label.style?.merge(const TextStyle(fontWeight: FontWeight.bold))
        : label.style;
    final message = label.data!;
    final painter = TextPainter(
      text: TextSpan(text: message, style: style),
      textDirection: label.textDirection ?? Directionality.of(context),
      textAlign: label.textAlign ?? inherited.textAlign ?? TextAlign.start,
      textScaler: label.textScaler ?? MediaQuery.textScalerOf(context),
      locale: label.locale ?? Localizations.maybeLocaleOf(context),
      strutStyle: label.strutStyle,
      textWidthBasis: label.textWidthBasis ?? inherited.textWidthBasis,
      textHeightBehavior:
          label.textHeightBehavior ??
          inherited.textHeightBehavior ??
          DefaultTextHeightBehavior.maybeOf(context),
      maxLines: label.maxLines,
      ellipsis: '…',
    );
    try {
      painter.layout(maxWidth: width);
      if (!painter.didExceedMaxLines) {
        return null;
      }
      final line = painter.computeLineMetrics().last;
      final position = painter.getPositionForOffset(
        Offset(line.left + line.width / 2, line.baseline - line.ascent / 2),
      );
      final boundary = painter.getLineBoundary(position);
      // Flutter already paints ellipsis when the last visible line wraps
      // naturally. It omits the glyph if that line ends at a hard break.
      return _hardBreak.matchAsPrefix(message, boundary.end) == null
          ? null
          : boundary;
    } finally {
      painter.dispose();
    }
  }

  Widget buildHorizontalWidgets(BuildContext context) {
    final theme = context.tTheme;
    final toastTheme =
        (Theme.of(context).extension<TToastThemeData>() ??
                const TToastThemeData())
            .merge(config);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: toastTheme.maxWidth ?? 185,
        maxHeight: (maxLines ?? 1) > 1 ? double.infinity : 94,
      ),
      child: Container(
        padding: toastTheme.resolvePadding(
          EdgeInsets.symmetric(horizontal: theme.size8, vertical: theme.size6),
        ),
        decoration: BoxDecoration(
          color: toastTheme.backgroundColor ?? theme.fontGray2,
          borderRadius: BorderRadius.circular(
            toastTheme.borderRadius ?? theme.radiusDefault,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TInternalIcon(
              iconData,
              size: toastTheme.resolveIconSize(context.tTheme.size8),
              color: toastTheme.iconColor ?? theme.textColorAnti,
            ),
            const SizedBox(width: 8),
            Flexible(child: _buildText(context, toastTheme)),
          ],
        ),
      ),
    );
  }

  Widget buildVerticalWidgets(BuildContext context) {
    final theme = context.tTheme;
    final toastTheme =
        (Theme.of(context).extension<TToastThemeData>() ??
                const TToastThemeData())
            .merge(config);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: toastTheme.maxWidth ?? 136),
      child: Container(
        padding: toastTheme.resolvePadding(
          EdgeInsets.all(context.tTheme.size8),
        ),
        decoration: BoxDecoration(
          color: toastTheme.backgroundColor ?? theme.fontGray2,
          borderRadius: BorderRadius.circular(
            toastTheme.borderRadius ?? theme.radiusDefault,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            TInternalIcon(
              iconData,
              size: toastTheme.resolveIconSize(context.tTheme.size10),
              color: toastTheme.iconColor ?? theme.textColorAnti,
            ),
            const SizedBox(height: 8),
            _buildText(context, toastTheme),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return iconTextDirection == IconTextDirection.horizontal
        ? buildHorizontalWidgets(context)
        : buildVerticalWidgets(context);
  }
}

class _TToastLoading extends StatelessWidget {
  final String? text;
  final Widget? customWidget;
  final TToastThemeData config;

  const _TToastLoading({this.text, this.customWidget, required this.config});

  @override
  Widget build(BuildContext context) {
    final theme = context.tTheme;
    final toastTheme =
        (Theme.of(context).extension<TToastThemeData>() ??
                const TToastThemeData())
            .merge(config);
    final maxWidth = math.max(102.0, toastTheme.maxWidth ?? 185.0);
    final defaultLabel = TTextStyled(
      text ?? context.resource.loadingWithPoint,
      font: toastTheme.textStyle != null ? null : theme.fontBodyMedium,
      style: toastTheme.textStyle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textColor: toastTheme.textStyle?.color ?? theme.textColorAnti,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: 102,
        minHeight: 102,
        maxWidth: maxWidth,
      ),
      child: Container(
        padding: toastTheme.resolvePadding(
          EdgeInsets.symmetric(horizontal: context.tTheme.size8),
        ),
        decoration: BoxDecoration(
          color: toastTheme.backgroundColor ?? theme.fontGray2,
          borderRadius: BorderRadius.circular(
            toastTheme.borderRadius ?? theme.radiusDefault,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            TCircleIndicator(
              color: toastTheme.iconColor ?? theme.textColorAnti,
              size: toastTheme.resolveIconSize(context.tTheme.size10),
              lineWidth: 4,
            ),
            const SizedBox(height: 8),
            customWidget == null
                ? defaultLabel
                : TTextStyleScope(
                    style: defaultLabel.getTextStyle(context),
                    child: customWidget!,
                  ),
          ],
        ),
      ),
    );
  }
}

class _TToastLoadingWithoutText extends StatelessWidget {
  final TToastThemeData config;

  const _TToastLoadingWithoutText({required this.config});

  @override
  Widget build(BuildContext context) {
    final theme = context.tTheme;
    final toastTheme =
        (Theme.of(context).extension<TToastThemeData>() ??
                const TToastThemeData())
            .merge(config);
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 80, minHeight: 80),
      child: Container(
        padding: toastTheme.resolvePadding(
          EdgeInsets.all(context.tTheme.size8),
        ),
        decoration: BoxDecoration(
          color: toastTheme.backgroundColor ?? theme.fontGray2,
          borderRadius: BorderRadius.circular(
            toastTheme.borderRadius ?? theme.radiusDefault,
          ),
        ),
        child: TCircleIndicator(
          color: toastTheme.iconColor ?? theme.textColorAnti,
          size: toastTheme.resolveIconSize(context.tTheme.size10),
          lineWidth: 4,
        ),
      ),
    );
  }
}

class _TTextToast extends StatelessWidget {
  final String? text;
  final int? maxLines;
  final BoxConstraints? constraints;
  final Widget? customWidget;
  final TToastThemeData config;

  const _TTextToast({
    this.text,
    this.maxLines,
    this.constraints,
    this.customWidget,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.tTheme;
    final toastTheme =
        (Theme.of(context).extension<TToastThemeData>() ??
                const TToastThemeData())
            .merge(config);
    final defaultLabel = TTextStyled(
      text ?? '',
      font: toastTheme.textStyle != null ? null : theme.fontBodyMedium,
      style: toastTheme.textStyle,
      maxLines: maxLines ?? 3,
      overflow: TextOverflow.ellipsis,
      textColor: toastTheme.textStyle?.color ?? theme.textColorAnti,
    );
    return ConstrainedBox(
      constraints:
          constraints ?? BoxConstraints(maxWidth: toastTheme.maxWidth ?? 185),
      child: Container(
        padding: toastTheme.resolvePadding(
          EdgeInsets.symmetric(horizontal: theme.size8, vertical: theme.size6),
        ),
        decoration: BoxDecoration(
          color: toastTheme.backgroundColor ?? theme.fontGray2,
          borderRadius: BorderRadius.circular(
            toastTheme.borderRadius ?? theme.radiusDefault,
          ),
        ),
        child: customWidget == null
            ? defaultLabel
            : TTextStyleScope(
                // Share typography, while custom content keeps its own layout.
                style: defaultLabel.getTextStyle(context),
                child: customWidget!,
              ),
      ),
    );
  }
}
