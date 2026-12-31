import 'dart:math' as math;

import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:material_ui/material_ui.dart';

import '../../theme/t_colors.dart';
import '../../theme/t_fonts.dart';
import '../../theme/t_radius.dart';
import '../../theme/t_shadows.dart';
import '../../theme/t_theme.dart';
import '../text/t_text.dart';
import '../text/t_text_resolve.dart';
import '../text/t_text_style_scope.dart';
import 't_popover_theme_data.dart';
import 't_popover_types.dart';

const double _kDefaultPopoverMaxWidth = 300;
const EdgeInsets _kDefaultPopoverPadding = EdgeInsets.all(12);
const double _kHorizontalArrowInset = 12;

/// 气泡弹层 Widget
class TPopoverWidget extends StatefulWidget {
  const TPopoverWidget({
    super.key,
    required this.context,
    required this.content,
    this.offset,
    this.colorPreset = TPopoverColorPreset.defaultTheme,
    this.placement = TPopoverPlacement.top,
    this.showArrow,
    this.arrowSize,
    this.padding,
    this.width,
    this.height,
    this.onTap,
    @Deprecated(
      'Use onLongPress instead. Deprecated in 1.1.0; remove in 2.0.0.',
    )
    VoidCallback? onLongTap,
    VoidCallback? onLongPress,
    this.onTapOutside,
    this.radius,
  }) : _onLongPress = onLongPress,
       _onLongTap = onLongPress ?? onLongTap;

  /// 上下文
  final BuildContext context;

  /// 气泡内容。
  final Widget content;

  /// 偏移
  final double? offset;

  /// 弹出气泡预设配色。
  final TPopoverColorPreset colorPreset;

  /// 浮层出现位置
  final TPopoverPlacement placement;

  /// 是否显示浮层箭头
  final bool? showArrow;

  /// 箭头大小
  final double? arrowSize;

  /// 内容内边距
  final EdgeInsetsGeometry? padding;

  /// 内容外框宽度（包含 padding）。
  final double? width;

  /// 内容外框高度（包含 padding）。
  final double? height;

  /// 点击事件
  final VoidCallback? onTap;

  /// 长按事件
  /// 与旧参数同时提供时优先使用本参数。
  // ignore: deprecated_member_use_from_same_package
  VoidCallback? get onLongPress => _onLongPress ?? onLongTap;

  final VoidCallback? _onLongPress;
  final VoidCallback? _onLongTap;

  /// 已废弃，此为兼容入口。请使用 [onLongPress]；将在 2.0.0 删除。
  @Deprecated('Use onLongPress instead. Deprecated in 1.1.0; remove in 2.0.0.')
  VoidCallback? get onLongTap => _onLongTap;

  /// 点击气泡外部时触发。
  final VoidCallback? onTapOutside;

  /// 圆角
  final BorderRadius? radius;

  @override
  State<TPopoverWidget> createState() => _TPopoverWidgetState();
}

class _TPopoverWidgetState extends State<TPopoverWidget> {
  TPopoverPlacement _resolvedPlacement = TPopoverPlacement.top;
  Offset _arrowTranslation = Offset.zero;
  bool _layoutReady = false;
  final Map<int, Offset> _outsidePointerDownPositions = {};

  @override
  void initState() {
    super.initState();
    _resolvedPlacement = widget.placement;
  }

  @override
  void didUpdateWidget(TPopoverWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.placement != widget.placement ||
        oldWidget.content != widget.content ||
        oldWidget.width != widget.width ||
        oldWidget.height != widget.height) {
      _resolvedPlacement = widget.placement;
      _arrowTranslation = Offset.zero;
      _layoutReady = false;
    }
  }

  void _handleTapOutsideDown(PointerDownEvent event) {
    _outsidePointerDownPositions[event.pointer] = event.position;
  }

  void _handleTapOutsideUp(PointerUpEvent event) {
    final downPosition = _outsidePointerDownPositions.remove(event.pointer);
    if (downPosition == null ||
        (event.position - downPosition).distanceSquared >
            kTouchSlop * kTouchSlop) {
      return;
    }
    widget.onTapOutside?.call();
  }

  TPopoverThemeData get _theme =>
      Theme.of(context).extension<TPopoverThemeData>() ??
      const TPopoverThemeData();

  double get _effectiveOffset => widget.offset ?? _theme.offset ?? 4;

  bool get _effectiveShowArrow => widget.showArrow ?? true;

  double get _effectiveArrowSize => widget.arrowSize ?? _theme.arrowSize ?? 8;

  EdgeInsetsGeometry? get _effectivePadding => widget.padding ?? _theme.padding;

  double get _effectiveMaxWidth => _theme.maxWidth ?? _kDefaultPopoverMaxWidth;

  EdgeInsetsGeometry get _resolvedPadding =>
      _effectivePadding ?? _kDefaultPopoverPadding;

  BorderRadius? get _effectiveRadius => widget.radius ?? _theme.borderRadius;

  TextStyle get _defaultContentTextStyle => TextStyle(
    color: _color,
    letterSpacing: 0,
    fontSize: context.tTheme.fontBodyLarge?.size ?? 16,
    height: context.tTheme.fontBodyLarge?.height ?? 1.5,
  );

  late Color _color;

  late Color _backgroundColor;

  /// 绘制箭头
  Widget _drawArrow() {
    var border = Border(
      right: BorderSide(
        width: _effectiveArrowSize,
        color: Colors.transparent,
        style: BorderStyle.solid,
      ),
      bottom: BorderSide(
        width: _effectiveArrowSize,
        color: _backgroundColor,
        style: BorderStyle.solid,
      ),
      left: BorderSide(
        width: _effectiveArrowSize,
        color: Colors.transparent,
        style: BorderStyle.solid,
      ),
    );
    if (_resolvedPlacement == TPopoverPlacement.bottom ||
        _resolvedPlacement == TPopoverPlacement.bottomLeft ||
        _resolvedPlacement == TPopoverPlacement.bottomRight) {
      border = Border(
        top: BorderSide(
          width: _effectiveArrowSize,
          color: _backgroundColor,
          style: BorderStyle.solid,
        ),
        right: BorderSide(
          width: _effectiveArrowSize,
          color: Colors.transparent,
          style: BorderStyle.solid,
        ),
        left: BorderSide(
          width: _effectiveArrowSize,
          color: Colors.transparent,
          style: BorderStyle.solid,
        ),
      );
    } else if (_resolvedPlacement == TPopoverPlacement.left ||
        _resolvedPlacement == TPopoverPlacement.leftTop ||
        _resolvedPlacement == TPopoverPlacement.leftBottom) {
      border = Border(
        top: BorderSide(
          width: _effectiveArrowSize,
          color: Colors.transparent,
          style: BorderStyle.solid,
        ),
        bottom: BorderSide(
          width: _effectiveArrowSize,
          color: Colors.transparent,
          style: BorderStyle.solid,
        ),
        right: BorderSide(
          width: _effectiveArrowSize,
          color: _backgroundColor,
          style: BorderStyle.solid,
        ),
      );
    } else if (_resolvedPlacement == TPopoverPlacement.right ||
        _resolvedPlacement == TPopoverPlacement.rightTop ||
        _resolvedPlacement == TPopoverPlacement.rightBottom) {
      border = Border(
        top: BorderSide(
          width: _effectiveArrowSize,
          color: Colors.transparent,
          style: BorderStyle.solid,
        ),
        bottom: BorderSide(
          width: _effectiveArrowSize,
          color: Colors.transparent,
          style: BorderStyle.solid,
        ),
        left: BorderSide(
          width: _effectiveArrowSize,
          color: _backgroundColor,
          style: BorderStyle.solid,
        ),
      );
    }
    return Container(
      width: 0,
      height: 0,
      decoration: BoxDecoration(border: border),
    );
  }

  /// 初始化主题
  void _initTheme() {
    switch (widget.colorPreset) {
      case TPopoverColorPreset.primary:
        _color = widget.context.tTheme.brandColor;
        _backgroundColor = widget.context.tTheme.brandColorLight;
        break;
      case TPopoverColorPreset.success:
        _color = widget.context.tTheme.successColor;
        _backgroundColor = widget.context.tTheme.successColorLight;
        break;
      case TPopoverColorPreset.warning:
        _color = widget.context.tTheme.warningColor;
        _backgroundColor = widget.context.tTheme.warningColorLight;
        break;
      case TPopoverColorPreset.danger:
        _color = widget.context.tTheme.errorColor;
        _backgroundColor = widget.context.tTheme.errorColorLight;
        break;
      case TPopoverColorPreset.light:
        _color = widget.context.tTheme.grayColor14;
        _backgroundColor = widget.context.tTheme.whiteColor1;
        break;
      case TPopoverColorPreset.defaultTheme:
        _color = widget.context.tTheme.textColorAnti;
        _backgroundColor = widget.context.tTheme.grayColor14;
        break;
    }
    _backgroundColor = _theme.backgroundColor ?? _backgroundColor;
  }

  /// 获取触发元素大小
  Rect? _getWidgetBounds(BuildContext context) {
    if (context case final Element element when !element.mounted) {
      return null;
    }
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox ||
        !renderObject.attached ||
        !renderObject.hasSize) {
      return null;
    }
    return Offset.zero & renderObject.size;
  }

  /// 获取触发元素坐标
  Offset? _getWidgetLocalToGlobal(BuildContext context) {
    if (context case final Element element when !element.mounted) {
      return null;
    }
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox ||
        !renderObject.attached ||
        !renderObject.hasSize) {
      return null;
    }
    return renderObject.localToGlobal(Offset.zero);
  }

  /// 获取箭头Widget
  Widget _getArrowWidget() {
    var margin = EdgeInsets.only(top: _effectiveArrowSize);
    switch (_resolvedPlacement) {
      case TPopoverPlacement.topLeft:
        margin = EdgeInsets.only(
          top: _effectiveArrowSize,
          left: _kHorizontalArrowInset,
        );
        break;
      case TPopoverPlacement.topRight:
        margin = EdgeInsets.only(
          top: _effectiveArrowSize,
          right: _kHorizontalArrowInset,
        );
        break;
      case TPopoverPlacement.bottomLeft:
        margin = EdgeInsets.only(
          bottom: _effectiveArrowSize,
          left: _kHorizontalArrowInset,
        );
        break;
      case TPopoverPlacement.bottom:
        margin = EdgeInsets.only(bottom: _effectiveArrowSize);
        break;
      case TPopoverPlacement.bottomRight:
        margin = EdgeInsets.only(
          bottom: _effectiveArrowSize,
          right: _kHorizontalArrowInset,
        );
        break;
      case TPopoverPlacement.rightTop:
        margin = EdgeInsets.only(
          top: _effectiveArrowSize + 6,
          right: _effectiveArrowSize,
        );
        break;
      case TPopoverPlacement.right:
        margin = EdgeInsets.only(right: _effectiveArrowSize);
        break;
      case TPopoverPlacement.rightBottom:
        margin = EdgeInsets.only(
          bottom: _effectiveArrowSize + 6,
          right: _effectiveArrowSize,
        );
        break;
      case TPopoverPlacement.leftTop:
        margin = EdgeInsets.only(
          top: _effectiveArrowSize + 6,
          left: _effectiveArrowSize,
        );
        break;
      case TPopoverPlacement.left:
        margin = EdgeInsets.only(left: _effectiveArrowSize);
        break;
      case TPopoverPlacement.leftBottom:
        margin = EdgeInsets.only(
          bottom: _effectiveArrowSize + 6,
          left: _effectiveArrowSize,
        );
        break;
      default:
        margin = EdgeInsets.only(top: _effectiveArrowSize);
    }
    return Transform.translate(
      offset: _arrowTranslation,
      child: Container(margin: margin, child: _drawArrow()),
    );
  }

  Widget _getContainerWidget() {
    // Layout wrappers do not change slot defaults; explicit child styles and
    // nearer TD text themes retain control of custom content typography.
    return TTextStyleScope(
      style: TTextResolve.resolve(
        context: context,
        style: _defaultContentTextStyle,
      ),
      child: Builder(builder: _contentContainer),
    );
  }

  Widget _contentContainer(BuildContext slotContext) {
    final plainTextSize = _resolvedPlainTextSize(slotContext);
    final minWidth =
        plainTextSize?.width ?? widget.width ?? _theme.minWidth ?? 0;
    final maxWidth = plainTextSize?.width ?? widget.width ?? _effectiveMaxWidth;
    final minHeight = plainTextSize?.height ?? widget.height ?? 0;
    final maxHeight =
        plainTextSize?.height ??
        widget.height ??
        _theme.maxHeight ??
        double.infinity;
    return Container(
      key: const Key('t-popover-content'),
      constraints: BoxConstraints(
        minWidth: math.min(minWidth, maxWidth),
        maxWidth: maxWidth,
        minHeight: math.min(minHeight, maxHeight),
        maxHeight: maxHeight,
      ),
      padding: _resolvedPadding,
      decoration: BoxDecoration(
        borderRadius:
            _effectiveRadius ??
            BorderRadius.circular(context.tTheme.radiusDefault),
        color: _backgroundColor,
        boxShadow: _theme.boxShadow ?? context.tTheme.shadow3 ?? const [],
      ),
      child: widget.content,
    );
  }

  Size? _resolvedPlainTextSize(BuildContext slotContext) {
    final content = widget.content;
    final Text text;
    final TextStyle style;
    if (content is TText &&
        content.data != null &&
        content.style == null &&
        content.font == null) {
      text = content.getRawText(context: slotContext);
      style = text.style!;
    } else if (content is Text &&
        content.data != null &&
        content.style == null &&
        content.textSpan == null) {
      text = content;
      style = _defaultContentTextStyle;
    } else {
      return null;
    }
    final defaults = DefaultTextStyle.of(slotContext);
    final overflow = text.overflow ?? defaults.overflow;
    final softWrap = text.softWrap ?? defaults.softWrap;
    final contentMaxWidth =
        (widget.width ?? _effectiveMaxWidth) - _resolvedPadding.horizontal;
    final textPainter =
        TextPainter(
          text: TextSpan(
            text: text.data,
            style: MediaQuery.boldTextOf(slotContext)
                ? style.merge(const TextStyle(fontWeight: FontWeight.bold))
                : style,
          ),
          strutStyle: text.strutStyle,
          locale: text.locale ?? Localizations.localeOf(slotContext),
          textDirection: text.textDirection ?? Directionality.of(slotContext),
          textAlign: text.textAlign ?? defaults.textAlign ?? TextAlign.start,
          maxLines: text.maxLines ?? defaults.maxLines,
          ellipsis: overflow == TextOverflow.ellipsis ? '\u2026' : null,
          textScaler: text.textScaler ?? MediaQuery.textScalerOf(slotContext),
          textWidthBasis: text.textWidthBasis ?? defaults.textWidthBasis,
          textHeightBehavior:
              text.textHeightBehavior ??
              defaults.textHeightBehavior ??
              DefaultTextHeightBehavior.maybeOf(slotContext),
        )..layout(
          maxWidth: softWrap || overflow == TextOverflow.ellipsis
              ? contentMaxWidth.clamp(0, double.infinity)
              : double.infinity,
        );
    final naturalWidth = textPainter.width + _resolvedPadding.horizontal;
    final resolvedWidth =
        widget.width ??
        math.min(
          _effectiveMaxWidth,
          math.max(_theme.minWidth ?? 0, naturalWidth),
        );
    final naturalHeight = textPainter.height + _resolvedPadding.vertical;
    textPainter.dispose();
    final resolvedHeight =
        widget.height ??
        (_theme.maxHeight == null
            ? naturalHeight
            : math.min(
                naturalHeight,
                math.max(_resolvedPadding.vertical, _theme.maxHeight!),
              ));
    return Size(resolvedWidth, resolvedHeight);
  }

  /// 获取子Widget
  Widget _getChild() {
    var children = [
      _getContainerWidget(),
      Visibility(visible: _effectiveShowArrow, child: _getArrowWidget()),
    ];
    var axis = CrossAxisAlignment.center;
    var direction = VerticalDirection.down;

    /// 设置子Widget垂直排列顺序
    switch (_resolvedPlacement) {
      case TPopoverPlacement.bottom:
      case TPopoverPlacement.bottomLeft:
      case TPopoverPlacement.bottomRight:
        direction = VerticalDirection.up;
        break;
      case TPopoverPlacement.right:
      case TPopoverPlacement.rightTop:
      case TPopoverPlacement.rightBottom:

        /// 反转内容和箭头
        children = [
          Visibility(visible: _effectiveShowArrow, child: _getArrowWidget()),
          _getContainerWidget(),
        ];
        break;
      default:
        direction = VerticalDirection.down;
        break;
    }

    /// 改变Row和Column交叉轴对齐位置，从而实现箭头位置
    switch (_resolvedPlacement) {
      case TPopoverPlacement.topLeft:
      case TPopoverPlacement.bottomLeft:
        axis = CrossAxisAlignment.start;
        break;
      case TPopoverPlacement.topRight:
      case TPopoverPlacement.bottomRight:
        axis = CrossAxisAlignment.end;
        break;
      case TPopoverPlacement.rightTop:
      case TPopoverPlacement.leftTop:
        axis = CrossAxisAlignment.start;
        break;
      case TPopoverPlacement.rightBottom:
      case TPopoverPlacement.leftBottom:
        axis = CrossAxisAlignment.end;
        break;
      default:
        axis = CrossAxisAlignment.center;
    }

    /// 横向布局
    if (_resolvedPlacement == TPopoverPlacement.right ||
        _resolvedPlacement == TPopoverPlacement.rightTop ||
        _resolvedPlacement == TPopoverPlacement.rightBottom ||
        _resolvedPlacement == TPopoverPlacement.left ||
        _resolvedPlacement == TPopoverPlacement.leftBottom ||
        _resolvedPlacement == TPopoverPlacement.leftTop) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: axis,
        children: children,
      );
    }

    /// 纵向布局
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: axis,
      verticalDirection: direction,
      children: children,
    );
  }

  TPopoverPlacement _oppositePlacement(TPopoverPlacement placement) {
    return switch (placement) {
      TPopoverPlacement.topLeft => TPopoverPlacement.bottomLeft,
      TPopoverPlacement.top => TPopoverPlacement.bottom,
      TPopoverPlacement.topRight => TPopoverPlacement.bottomRight,
      TPopoverPlacement.bottomLeft => TPopoverPlacement.topLeft,
      TPopoverPlacement.bottom => TPopoverPlacement.top,
      TPopoverPlacement.bottomRight => TPopoverPlacement.topRight,
      TPopoverPlacement.leftTop => TPopoverPlacement.rightTop,
      TPopoverPlacement.left => TPopoverPlacement.right,
      TPopoverPlacement.leftBottom => TPopoverPlacement.rightBottom,
      TPopoverPlacement.rightTop => TPopoverPlacement.leftTop,
      TPopoverPlacement.right => TPopoverPlacement.left,
      TPopoverPlacement.rightBottom => TPopoverPlacement.leftBottom,
    };
  }

  bool _isTopPlacement(TPopoverPlacement placement) =>
      placement == TPopoverPlacement.topLeft ||
      placement == TPopoverPlacement.top ||
      placement == TPopoverPlacement.topRight;

  bool _isBottomPlacement(TPopoverPlacement placement) =>
      placement == TPopoverPlacement.bottomLeft ||
      placement == TPopoverPlacement.bottom ||
      placement == TPopoverPlacement.bottomRight;

  bool _isLeftPlacement(TPopoverPlacement placement) =>
      placement == TPopoverPlacement.leftTop ||
      placement == TPopoverPlacement.left ||
      placement == TPopoverPlacement.leftBottom;

  bool _isRightPlacement(TPopoverPlacement placement) =>
      placement == TPopoverPlacement.rightTop ||
      placement == TPopoverPlacement.right ||
      placement == TPopoverPlacement.rightBottom;

  TPopoverPlacement _resolvePlacement({
    required TPopoverPlacement requested,
    required Rect anchorRect,
    required Rect viewport,
    required Size totalSize,
  }) {
    final requiredVerticalSpace = totalSize.height + _effectiveOffset;
    final requiredHorizontalSpace = totalSize.width + _effectiveOffset;
    final hasTopSpace = anchorRect.top - viewport.top >= requiredVerticalSpace;
    final hasBottomSpace =
        viewport.bottom - anchorRect.bottom >= requiredVerticalSpace;
    final hasLeftSpace =
        anchorRect.left - viewport.left >= requiredHorizontalSpace;
    final hasRightSpace =
        viewport.right - anchorRect.right >= requiredHorizontalSpace;

    if (_isTopPlacement(requested) && !hasTopSpace && hasBottomSpace) {
      return _oppositePlacement(requested);
    }
    if (_isBottomPlacement(requested) && !hasBottomSpace && hasTopSpace) {
      return _oppositePlacement(requested);
    }
    if (_isLeftPlacement(requested) && !hasLeftSpace && hasRightSpace) {
      return _oppositePlacement(requested);
    }
    if (_isRightPlacement(requested) && !hasRightSpace && hasLeftSpace) {
      return _oppositePlacement(requested);
    }
    return requested;
  }

  double _arrowSafeInset(Size popoverSize, TPopoverPlacement placement) {
    final radius =
        (_effectiveRadius ??
                BorderRadius.circular(context.tTheme.radiusDefault))
            .resolve(Directionality.of(context));
    final largestRadius = [
      radius.topLeft.x,
      radius.topRight.x,
      radius.bottomLeft.x,
      radius.bottomRight.x,
    ].reduce(math.max);
    final extent = _isLeftPlacement(placement) || _isRightPlacement(placement)
        ? popoverSize.height
        : popoverSize.width;
    return math.min(extent / 2, largestRadius + _effectiveArrowSize);
  }

  double _baseArrowCenter(Size popoverSize, TPopoverPlacement placement) {
    final horizontalArrowCenterInset =
        _kHorizontalArrowInset + _effectiveArrowSize;
    final verticalArrowCenterInset = _effectiveArrowSize * 2;
    return switch (placement) {
      TPopoverPlacement.topLeft ||
      TPopoverPlacement.bottomLeft => horizontalArrowCenterInset,
      TPopoverPlacement.topRight || TPopoverPlacement.bottomRight =>
        popoverSize.width - horizontalArrowCenterInset,
      TPopoverPlacement.leftTop ||
      TPopoverPlacement.rightTop => verticalArrowCenterInset + 6,
      TPopoverPlacement.leftBottom || TPopoverPlacement.rightBottom =>
        popoverSize.height - verticalArrowCenterInset - 6,
      TPopoverPlacement.top ||
      TPopoverPlacement.bottom => popoverSize.width / 2,
      TPopoverPlacement.left ||
      TPopoverPlacement.right => popoverSize.height / 2,
    };
  }

  Offset _resolveArrowTranslation({
    required TPopoverPlacement placement,
    required Rect anchorRect,
    required Size popoverSize,
    required double left,
    required double top,
  }) {
    if (!_effectiveShowArrow) {
      return Offset.zero;
    }
    if (placement == TPopoverPlacement.topLeft ||
        placement == TPopoverPlacement.topRight ||
        placement == TPopoverPlacement.bottomLeft ||
        placement == TPopoverPlacement.bottomRight) {
      return Offset.zero;
    }
    final horizontal =
        _isLeftPlacement(placement) || _isRightPlacement(placement);
    final extent = horizontal ? popoverSize.height : popoverSize.width;
    final desiredCenter = horizontal
        ? anchorRect.center.dy - top
        : anchorRect.center.dx - left;
    final safeInset = _arrowSafeInset(popoverSize, placement);
    final targetCenter = desiredCenter
        .clamp(safeInset, math.max(safeInset, extent - safeInset))
        .toDouble();
    final translation = targetCenter - _baseArrowCenter(popoverSize, placement);
    return horizontal ? Offset(0, translation) : Offset(translation, 0);
  }

  double _rawTop({
    required TPopoverPlacement placement,
    required Rect anchorRect,
    required Size popoverSize,
    required double arrowSize,
  }) {
    return switch (placement) {
      TPopoverPlacement.bottomLeft ||
      TPopoverPlacement.bottom ||
      TPopoverPlacement.bottomRight => anchorRect.bottom + _effectiveOffset,
      TPopoverPlacement.rightTop || TPopoverPlacement.leftTop => anchorRect.top,
      TPopoverPlacement.rightBottom ||
      TPopoverPlacement.leftBottom => anchorRect.bottom - popoverSize.height,
      TPopoverPlacement.right ||
      TPopoverPlacement.left => anchorRect.center.dy - popoverSize.height / 2,
      _ => anchorRect.top - popoverSize.height - _effectiveOffset - arrowSize,
    };
  }

  double _rawLeft({
    required TPopoverPlacement placement,
    required Rect anchorRect,
    required Size popoverSize,
    required double arrowSize,
  }) {
    return switch (placement) {
      TPopoverPlacement.topLeft ||
      TPopoverPlacement.bottomLeft => anchorRect.left,
      TPopoverPlacement.topRight ||
      TPopoverPlacement.bottomRight => anchorRect.right - popoverSize.width,
      TPopoverPlacement.rightTop ||
      TPopoverPlacement.right ||
      TPopoverPlacement.rightBottom => anchorRect.right + _effectiveOffset,
      TPopoverPlacement.leftTop ||
      TPopoverPlacement.left ||
      TPopoverPlacement.leftBottom =>
        anchorRect.left - popoverSize.width - arrowSize - _effectiveOffset,
      _ => anchorRect.center.dx - popoverSize.width / 2,
    };
  }

  Offset _positionPopover(
    Size overlaySize,
    Size childSize,
    Rect anchorRect,
    MediaQueryData mediaQuery,
  ) {
    final arrowSize = _effectiveShowArrow ? _effectiveArrowSize : 0.0;
    final requestedIsHorizontal =
        _isLeftPlacement(widget.placement) ||
        _isRightPlacement(widget.placement);
    final popoverSize = requestedIsHorizontal
        ? Size(math.max(0.0, childSize.width - arrowSize), childSize.height)
        : Size(childSize.width, math.max(0.0, childSize.height - arrowSize));
    final minLeft = mediaQuery.padding.left;
    final minTop = mediaQuery.padding.top;
    final bottomInset = math.max(
      mediaQuery.padding.bottom,
      mediaQuery.viewInsets.bottom,
    );
    final viewport = Rect.fromLTRB(
      minLeft,
      minTop,
      overlaySize.width - mediaQuery.padding.right,
      overlaySize.height - bottomInset,
    );
    final resolvedPlacement = _resolvePlacement(
      requested: widget.placement,
      anchorRect: anchorRect,
      viewport: viewport,
      totalSize: childSize,
    );
    final rawTop = _rawTop(
      placement: resolvedPlacement,
      anchorRect: anchorRect,
      popoverSize: popoverSize,
      arrowSize: arrowSize,
    );
    final rawLeft = _rawLeft(
      placement: resolvedPlacement,
      anchorRect: anchorRect,
      popoverSize: popoverSize,
      arrowSize: arrowSize,
    );
    final maxLeft = math.max(
      minLeft,
      overlaySize.width - mediaQuery.padding.right - childSize.width,
    );
    final maxTop = math.max(
      minTop,
      overlaySize.height - bottomInset - childSize.height,
    );
    final left = rawLeft.clamp(minLeft, maxLeft).toDouble();
    final top = rawTop.clamp(minTop, maxTop).toDouble();
    final arrowTranslation = _resolveArrowTranslation(
      placement: resolvedPlacement,
      anchorRect: anchorRect,
      popoverSize: popoverSize,
      left: left,
      top: top,
    );
    _scheduleLayoutResult(resolvedPlacement, arrowTranslation);
    return Offset(left, top);
  }

  void _scheduleLayoutResult(
    TPopoverPlacement placement,
    Offset arrowTranslation,
  ) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (_layoutReady &&
          _resolvedPlacement == placement &&
          _arrowTranslation == arrowTranslation) {
        return;
      }
      setState(() {
        _layoutReady = true;
        _resolvedPlacement = placement;
        _arrowTranslation = arrowTranslation;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    _initTheme();
    if (widget.context case final Element element when !element.mounted) {
      return const SizedBox.shrink();
    }
    final anchorOffset = _getWidgetLocalToGlobal(widget.context) ?? Offset.zero;
    final anchorBounds = _getWidgetBounds(widget.context) ?? Rect.zero;
    final anchorRect = anchorOffset & anchorBounds.size;
    final mediaQuery = MediaQuery.of(context);
    var popover = _getChild();
    if (widget.onTap != null || widget.onLongPress != null) {
      popover = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: popover,
      );
    }
    if (widget.onTapOutside != null) {
      popover = TapRegion(
        key: const Key('t-popover-outside-dismiss'),
        onTapOutside: _handleTapOutsideDown,
        onTapUpOutside: _handleTapOutsideUp,
        child: popover,
      );
    }
    final positionedPopover = IgnorePointer(
      ignoring: !_layoutReady,
      child: Opacity(
        opacity: _layoutReady ? 1 : 0,
        child: CustomSingleChildLayout(
          delegate: _PopoverLayoutDelegate(
            positionChild: (overlaySize, childSize) => _positionPopover(
              overlaySize,
              childSize,
              anchorRect,
              mediaQuery,
            ),
          ),
          child: popover,
        ),
      ),
    );
    if (widget.onTapOutside == null) {
      return positionedPopover;
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fromRect(
          rect: anchorRect,
          child: GestureDetector(
            key: const Key('t-popover-anchor-dismiss'),
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTapOutside,
            child: const SizedBox.expand(),
          ),
        ),
        positionedPopover,
      ],
    );
  }
}

class _PopoverLayoutDelegate extends SingleChildLayoutDelegate {
  const _PopoverLayoutDelegate({required this.positionChild});

  final Offset Function(Size overlaySize, Size childSize) positionChild;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      positionChild(size, childSize);

  @override
  bool shouldRelayout(_PopoverLayoutDelegate oldDelegate) => true;
}
