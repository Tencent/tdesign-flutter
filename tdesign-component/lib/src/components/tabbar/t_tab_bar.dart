import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:tdesign_flutter_icons/tdesign_flutter_icons.dart' show TIcons;

import '../../theme/basic.dart';
import '../../theme/t_colors.dart';
import '../../theme/t_fonts.dart';
import '../../theme/t_internal_material.dart';
import '../../theme/t_radius.dart';
import '../../theme/t_shadows.dart';
import '../../theme/t_sizes.dart';
import '../../theme/t_theme.dart';
import '../badge/t_badge.dart';
import '../badge/t_badge_internal.dart';
import '../badge/t_badge_layout.dart';
import '../text/t_text_resolve.dart';
import '../text/t_text_style_scope.dart';
import '../text/t_text_styled.dart';
import 't_tab_bar_theme_data.dart';

/// 展开项 向下箭头宽
const double _kArrowWidth = 13.5;

/// 展开项  向下箭头高
const double _kArrowHeight = 8;

/// 展开项选项弹窗 单个item最低高度
const double _kMenuItemMinHeight = 23;

/// 展开项弹窗 单个item默认高度
const double _kDefaultMenuItemHeight = 48;

/// 展开项弹窗默认最小宽度
const double _kDefaultMenuMinWidth = 107;

/// 展开项弹窗默认宽度相对按钮宽度的收缩量
const double _kDefaultMenuItemWidthShrink = 20;

/// 导航栏默认高度

/// 图标项与图文项的默认图标尺寸；显式 Icon.size 仍优先。
const double _kDefaultTabIconSize = 20;

/// 左右图文项的内置图文间距；上下排列不留额外间距。
const double _kInlineIconTextGap = 4;

/// 标签栏垂直内边距；胶囊栏沿用 8px 横向内边距和项间距。
const double _kCapsuleOuterMargin = 16;
const double _kBarPadding = 8;
const double _kItemGap = 8;

/// 普通栏每项水平内边距：不超过 3 项时 12px，更多项时 8px。
/// 选中背景位于项的内容盒中，因而宽度随项数变化，而非覆盖整项。
const double _kRegularItemInset = 12;
const double _kCrowdedItemInset = 8;

/// 展开项弹窗弹出动画时间
const Duration _kPopupMenuDuration = Duration(milliseconds: 10);

/// 展开项弹窗距离触发按钮的间距
const double _kPopupButtonPadding = 8.0;

/// 展开项弹窗箭头和触发按钮的间距
const double _kPopupArrowGap = 4.0;

/// 纯文本标签比图标锚点宽，默认向逻辑起始方向收进 6px。
const Offset _kTextBadgeOffset = Offset(-6, 0);

/// 展开项弹窗距离视口边界的安全距离
const double _kPopupViewportPadding = 8.0;

/// 底部标签栏内容类型。
enum TTabBarType {
  /// 纯文本标签栏。
  text,

  /// 图标加文本标签栏。
  iconText,

  /// 纯图标标签栏。
  icon,

  /// 带弹出菜单的双层级文本标签栏。
  doubleLayer,
}

/// 单个标签项的选中样式。
enum TTabBarItemStyle {
  /// 仅改变前景色。
  normal,

  /// 使用浅色胶囊背景强调选中项。
  label,
}

/// 标签栏容器样式。
enum TTabBarStyle {
  /// 铺满父容器。
  filled,

  /// 带外边距、圆角和阴影的悬浮胶囊。
  capsule,
}

/// 图文标签项中图标与文字的排列方式，仅对 [TTabBarType.iconText] 生效。
enum TTabBarIconTextLayout {
  /// 图标在上、文字在下；默认布局。
  stacked,

  /// 图标在左、文字在右。
  inline,
}

/// 底部标签栏基本类型
enum _TTabBarBasicType {
  /// 单层级纯文本标签栏
  text,

  /// 文本加图标标签栏
  iconText,

  /// 纯图标标签栏
  icon,

  /// 双层级纯文本标签栏
  expansionPanel,
}

/// 底部标签栏组件样式
/// 指示器动画类型
enum TTabBarIndicatorAnimation {
  /// 无动画，瞬间切换
  none,

  /// 线性滑动：指示器匀速从一个 tab 滑到另一个
  linear,

  /// 弹性动画：指示器先拉伸后收缩
  elastic,
}

extension _TTabBarTypeResolve on TTabBarType {
  _TTabBarBasicType get basicType {
    switch (this) {
      case TTabBarType.text:
        return _TTabBarBasicType.text;
      case TTabBarType.iconText:
        return _TTabBarBasicType.iconText;
      case TTabBarType.icon:
        return _TTabBarBasicType.icon;
      case TTabBarType.doubleLayer:
        return _TTabBarBasicType.expansionPanel;
    }
  }
}

/// 单个 tab 配置
class TTabBarItemConfig {
  const TTabBarItemConfig({
    this.onTap,
    this.selectedIcon,
    this.unselectedIcon,
    this.tabText,
    this.selectTabTextStyle,
    this.unselectTabTextStyle,
    this.badge,
    this.popUpButtonConfig,
    this.onLongPress,
    @Deprecated(
      'Use notifyOnReselect instead. Deprecated in 1.1.0; remove in 2.0.0.',
    )
    bool allowMultipleTaps = false,
    bool? notifyOnReselect,
  }) : _notifyOnReselect = notifyOnReselect,
       _allowMultipleTaps = notifyOnReselect ?? allowMultipleTaps;

  /// 选中时图标。未指定尺寸的 Icon 默认使用 TabBar 的 20px 图标尺寸；
  /// Icon 自身显式指定的尺寸优先。
  final Widget? selectedIcon;

  /// 未选中时图标。尺寸默认值与 [selectedIcon] 相同。
  final Widget? unselectedIcon;

  /// tab 文本
  final String? tabText;

  /// 选中时的文字样式，按字段覆盖继承主题与内置默认值。
  final TextStyle? selectTabTextStyle;

  /// 未选中时的文字样式，按字段覆盖继承主题与内置默认值。
  final TextStyle? unselectTabTextStyle;

  /// 标签项被选中时的附加点击回调。
  ///
  /// 点击未选中项时，在 [TTabBar.onChanged] 之前调用；重复点击当前选中项时，
  /// 仅当 [notifyOnReselect] 为 true 才调用。整栏禁用时不会调用。
  final GestureTapCallback? onTap;

  /// 展示在标签内容右上角的徽标；为空时不显示。
  ///
  /// 徽标内容和样式由 [TBadgeConfig] 描述，[TBadgeConfig.offset] 可用于逐项
  /// 调整默认位置。纯文本项未设置实例 offset 时使用 TabBar 的
  /// 文本徽标默认位置；纯图标项与上下排列的图文项以图标作为锚点，
  /// 左右排列的图文项以整组图文作为锚点，均使用徽标的默认右上角位置。
  /// 显式 offset 优先于组件默认值，不读取 Material BadgeTheme。
  ///
  /// TabBar 自己拥有徽标锚点与点击区域；点击行为通过 [onTap] 配置。调用方
  /// 已经拥有目标 Widget 时，应直接使用 [TBadge] 包装该 Widget。
  final TBadgeConfig? badge;

  /// 弹窗配置
  final TTabBarPopUpBtnConfig? popUpButtonConfig;

  /// 是否允许重复点击当前选中项时再次调用 [onTap]，默认为 false。
  ///
  /// 该字段不影响点击未选中项，也不会让 [TTabBar.onChanged] 重复通知当前值。
  /// 与旧参数同时提供时优先使用本参数。
  // ignore: deprecated_member_use_from_same_package
  bool get notifyOnReselect => _notifyOnReselect ?? allowMultipleTaps;

  final bool? _notifyOnReselect;
  final bool _allowMultipleTaps;

  /// 已废弃，此为兼容入口。请使用 [notifyOnReselect]；将在 2.0.0 删除。
  @Deprecated(
    'Use notifyOnReselect instead. Deprecated in 1.1.0; remove in 2.0.0.',
  )
  bool get allowMultipleTaps => _allowMultipleTaps;

  /// 长按事件
  final GestureLongPressCallback? onLongPress;
}

class TTabBar extends StatefulWidget {
  TTabBar({
    super.key,
    required this.type,
    required this.navigationTabs,
    this.itemStyle = TTabBarItemStyle.label,
    this.style = TTabBarStyle.filled,
    this.iconTextLayout = TTabBarIconTextLayout.stacked,
    this.split = false,
    this.useSafeArea = true,
    this.needInkWell = false,
    this.indicatorAnimation = TTabBarIndicatorAnimation.none,
    this.animationDuration,
    this.animationCurve,
    required this.value,
    this.onChanged,
  }) : assert(() {
         if (navigationTabs.isEmpty) {
           throw FlutterError('[TTabBar] please set at least one tab!');
         }
         final basicType = type.basicType;
         if (basicType == _TTabBarBasicType.text) {
           for (final item in navigationTabs) {
             if (item.tabText == null) {
               throw FlutterError(
                 '[TTabBar] type contains text, but not set tabText.',
               );
             }
           }
         }
         if (basicType == _TTabBarBasicType.icon) {
           for (final item in navigationTabs) {
             if (item.selectedIcon == null || item.unselectedIcon == null) {
               throw FlutterError(
                 '[TTabBar] type contains icon,'
                 'but has no set icon.',
               );
             }
           }
         }
         if (basicType == _TTabBarBasicType.iconText) {
           for (final item in navigationTabs) {
             if (item.tabText == null ||
                 item.selectedIcon == null ||
                 item.unselectedIcon == null) {
               throw FlutterError(
                 '[TTabBar] type contains iconText,'
                 'but not set tabText or icon.',
               );
             }
           }
         }
         if (value < 0 || value >= navigationTabs.length) {
           throw FlutterError(
             '[TTabBar] value must in [0,navigationTabs.length)',
           );
         }
         return true;
       }());

  /// 标签栏内容类型。
  final TTabBarType type;

  /// 单个标签项的选中样式。
  final TTabBarItemStyle itemStyle;

  /// 标签栏容器样式。
  final TTabBarStyle style;

  /// 图文项的图标与文字排列方式；仅当 [type] 为 [TTabBarType.iconText] 时生效。
  ///
  /// 默认为 [TTabBarIconTextLayout.stacked]。上下排列时图文间距为 0px，
  /// 左右排列时为 4px。该参数不改变标签栏
  /// 自身的水平方向，也不影响双层级菜单入口。
  final TTabBarIconTextLayout iconTextLayout;

  _TTabBarBasicType get _basicType => type.basicType;

  TTabBarItemStyle get _componentType => itemStyle;

  TTabBarStyle get _selectionType => style;

  /// tabs配置
  final List<TTabBarItemConfig> navigationTabs;

  /// 是否使用竖线分隔；[itemStyle] 为 [TTabBarItemStyle.label] 时不显示。
  final bool split;

  /// 是否填充底部安全区域；默认 true，使用标签栏背景色填充。
  /// 嵌入页面内部且不需要底部安全区时可设为 false。
  final bool useSafeArea;

  /// 是否需要水波纹效果
  final bool needInkWell;

  /// 指示器动画类型
  final TTabBarIndicatorAnimation indicatorAnimation;

  /// 动画时长
  /// null 时为 300 毫秒。
  final Duration? animationDuration;

  /// 动画曲线
  /// null 时使用 Curves.easeInOutCubic。
  final Curve? animationCurve;

  /// 选中的 index
  final int value;

  /// 选中项变化；null 时整栏禁用
  final ValueChanged<int>? onChanged;

  @override
  State<TTabBar> createState() => _TTabBarState();
}

class _TTabBarState extends State<TTabBar> with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _animationController;
  Animation<double>? _animation;
  final Map<int, String> _popUpSelections = <int, String>{};

  /// P1 ThemeExtension 回退后的有效值
  late double _effectiveBarHeight;
  late Color _effectiveSelectedBgColor;
  late Color? _effectiveUnselectedBgColor;
  late Color _effectiveBackgroundColor;
  late double _effectiveDividerHeight;
  late double _effectiveDividerThickness;
  late Color _effectiveDividerColor;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.value;

    // 初始化动画控制器
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    // 初始化动画（初始位置）
    _animation = AlwaysStoppedAnimation(_selectedIndex.toDouble());
  }

  @override
  void didUpdateWidget(covariant TTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _resolveEffectiveValues();
    if (widget.value != _selectedIndex) {
      _animateToIndex(widget.value);
    } else if (widget.indicatorAnimation != oldWidget.indicatorAnimation) {
      _animationController.stop();
      _animation = AlwaysStoppedAnimation(_selectedIndex.toDouble());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolveEffectiveValues();
  }

  void _resolveEffectiveValues() {
    final theme = Theme.of(context).extension<TTabBarThemeData>();
    _effectiveBarHeight =
        theme?.resolveBarHeight(context.tTheme.size14) ?? context.tTheme.size14;
    _effectiveSelectedBgColor =
        theme?.selectedBgColor ?? context.tTheme.brandColorLight;
    _effectiveUnselectedBgColor = theme?.unselectedBgColor;
    _effectiveBackgroundColor =
        theme?.backgroundColor ?? context.tTheme.bgColorContainer;
    _effectiveDividerHeight = theme?.dividerHeight ?? 32;
    _effectiveDividerThickness = theme?.dividerThickness ?? 0.5;
    _effectiveDividerColor = theme?.dividerColor ?? context.tTheme.grayColor3;
    _animationController.duration =
        widget.animationDuration ?? const Duration(milliseconds: 300);
  }

  double _defaultContentHeight(double itemWidth) {
    if (widget.type == TTabBarType.icon) {
      return context.tTheme.size14;
    }
    final stacked =
        widget.type == TTabBarType.iconText &&
        widget.iconTextLayout == TTabBarIconTextLayout.stacked;
    final font = widget.type == TTabBarType.iconText
        ? (stacked
              ? context.tTheme.fontBodyExtraSmall!
              : context.tTheme.fontBodyLarge!)
        : context.tTheme.fontTitleMedium!;
    final extras = widget.type == TTabBarType.iconText && !stacked
        ? _kDefaultTabIconSize + _kInlineIconTextGap
        : 0;
    var height = context.tTheme.size14;
    for (final config in widget.navigationTabs) {
      for (final selected in [false, true]) {
        final style = TTextResolve.resolve(
          context: context,
          defaults: TextStyle(
            fontSize: font.size,
            height: font.height,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
          style: selected
              ? config.selectTabTextStyle
              : config.unselectTabTextStyle,
        );
        final text = TTextStyled(
          config.tabText ?? '',
          centerLeading: true,
          maxLines: widget.type == TTabBarType.iconText && !stacked ? 1 : null,
          style: style,
        );
        final size = text.naturalSize(
          context,
          maxWidth: math.max(
            0,
            itemWidth -
                extras -
                (widget.type == TTabBarType.doubleLayer &&
                        config.popUpButtonConfig != null
                    ? 16 + 5 + _kArrowWidth + _kPopupArrowGap
                    : 0),
          ),
        );
        height = math.max(
          height,
          size.height + (stacked ? _kDefaultTabIconSize : 0) + 2 * _kBarPadding,
        );
      }
    }
    return height;
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var isCapsuleOutlineType = widget._selectionType == TTabBarStyle.capsule;
    var safeAreaBottomHeight = MediaQuery.of(context).padding.bottom;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (BuildContext context, Widget? child) {
        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final count = widget.navigationTabs.length;
            final barWidth = math.max(
              0.0,
              constraints.maxWidth -
                  (isCapsuleOutlineType ? 2 * _kCapsuleOuterMargin : 0),
            );
            final itemInset = isCapsuleOutlineType
                ? _kBarPadding
                : count > 3
                ? _kCrowdedItemInset
                : _kRegularItemInset;
            final barPadding = math.min(itemInset, barWidth / 2);
            final contentWidth = barWidth - 2 * barPadding;
            final itemGap = count > 1
                ? math.min(
                    isCapsuleOutlineType ? _kItemGap : 2 * itemInset,
                    contentWidth / (count - 1),
                  )
                : 0.0;
            final itemWidth = math.max(
              0.0,
              (contentWidth - itemGap * (count - 1)) / count,
            );

            if (Theme.of(context).extension<TTabBarThemeData>()?.barHeight ==
                null) {
              _effectiveBarHeight = _defaultContentHeight(itemWidth);
            }
            Widget result = Container(
              height: _effectiveBarHeight,
              alignment: Alignment.center,
              margin: isCapsuleOutlineType
                  ? const EdgeInsets.symmetric(horizontal: _kCapsuleOuterMargin)
                  : null,
              decoration: isCapsuleOutlineType
                  ? ShapeDecoration(
                      color: _effectiveBackgroundColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          context.tTheme.radiusRound,
                        ),
                      ),
                      shadows: context.tTheme.shadow3,
                    )
                  : BoxDecoration(color: _effectiveBackgroundColor),
              foregroundDecoration: !isCapsuleOutlineType
                  ? BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: context.tTheme.borderLevel1Color,
                          width: 0.5,
                        ),
                      ),
                    )
                  : null,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // 动画指示器（在底层）
                  _buildAnimatedIndicator(
                    context,
                    itemWidth,
                    barPadding: barPadding,
                    itemGap: itemGap,
                  ),
                  // Tab 项（在上层）
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: barPadding,
                      vertical: math.min(_kBarPadding, _effectiveBarHeight / 2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(count, (index) {
                        return _item(index, itemWidth);
                      }),
                    ),
                  ),
                  // 分割线（在最上层）
                  _verticalDivider(),
                ],
              ),
            );
            if (widget.useSafeArea) {
              result = Container(
                padding: EdgeInsets.only(bottom: safeAreaBottomHeight),
                color: _effectiveBackgroundColor,
                child: result,
              );
            }
            final isDisabled = widget.onChanged == null;
            return Semantics(
              enabled: !isDisabled,
              child: AnimatedOpacity(
                opacity: isDisabled ? 0.4 : 1,
                duration: const Duration(milliseconds: 150),
                child: AbsorbPointer(absorbing: isDisabled, child: result),
              ),
            );
          },
        );
      },
    );
  }

  void _onTap(int index) {
    final onChanged = widget.onChanged;
    if (onChanged == null) {
      return;
    }
    if (_selectedIndex == index) {
      if (widget.navigationTabs[index].notifyOnReselect) {
        widget.navigationTabs[index].onTap?.call();
      }
      return;
    }
    widget.navigationTabs[index].onTap?.call();
    onChanged(index);
    final popUpButtonConfig = widget.navigationTabs[index].popUpButtonConfig;
    if (popUpButtonConfig != null &&
        !popUpButtonConfig.expandOnTap &&
        popUpButtonConfig.items.isNotEmpty) {
      final lastSelected = _popUpSelections[index];
      final hasLastSelected =
          lastSelected != null &&
          popUpButtonConfig.items.any((item) => item.value == lastSelected);
      final selectedValue = hasLastSelected
          ? lastSelected
          : popUpButtonConfig.items.first.value;
      _popUpSelections[index] = selectedValue;
      popUpButtonConfig.onSelected(selectedValue);
    }
  }

  /// 动画切换到指定索引
  void _animateToIndex(int index) {
    final start = _animation?.value ?? _selectedIndex.toDouble();
    _selectedIndex = index;
    _animationController.stop();

    if (widget.indicatorAnimation == TTabBarIndicatorAnimation.none) {
      // 无动画，直接切换
      _animation = AlwaysStoppedAnimation(index.toDouble());
      return;
    }

    // 创建新的动画
    _animation = _animationController.drive(
      Tween<double>(begin: start, end: index.toDouble()).chain(
        CurveTween(curve: widget.animationCurve ?? Curves.easeInOutCubic),
      ),
    );

    // 播放动画
    _animationController.forward(from: 0.0);
  }

  /// 构建动画指示器
  Widget _buildAnimatedIndicator(
    BuildContext context,
    double itemWidth, {
    required double barPadding,
    required double itemGap,
  }) {
    // 只有 label 样式才显示背景指示器
    if (widget._componentType != TTabBarItemStyle.label) {
      return const SizedBox.shrink();
    }

    // 无动画模式不显示（由各个 item 自己渲染）
    if (widget.indicatorAnimation == TTabBarIndicatorAnimation.none) {
      return const SizedBox.shrink();
    }

    final animValue = _animation?.value ?? _selectedIndex.toDouble();

    switch (widget.indicatorAnimation) {
      case TTabBarIndicatorAnimation.linear:
        return _buildLinearIndicator(
          context,
          itemWidth,
          animValue,
          barPadding: barPadding,
          itemGap: itemGap,
        );
      case TTabBarIndicatorAnimation.elastic:
        return _buildElasticIndicator(
          context,
          itemWidth,
          animValue,
          barPadding: barPadding,
          itemGap: itemGap,
        );
      case TTabBarIndicatorAnimation.none:
        return const SizedBox.shrink();
    }
  }

  /// 线性滑动指示器
  Widget _buildLinearIndicator(
    BuildContext context,
    double itemWidth,
    double animValue, {
    required double barPadding,
    required double itemGap,
  }) {
    final left = barPadding + animValue * (itemWidth + itemGap);
    final height = math.max(0.0, _effectiveBarHeight - 2 * _kBarPadding);

    return Positioned(
      left: left,
      child: Container(
        width: itemWidth,
        height: height,
        decoration: BoxDecoration(
          color: _effectiveSelectedBgColor,
          borderRadius: BorderRadius.circular(context.tTheme.radiusRound),
        ),
      ),
    );
  }

  /// 弹性拉伸指示器
  Widget _buildElasticIndicator(
    BuildContext context,
    double itemWidth,
    double animValue, {
    required double barPadding,
    required double itemGap,
  }) {
    final step = itemWidth + itemGap;
    final start = barPadding;

    // 计算起始和目标索引
    final fromIndex = animValue.floor();
    final toIndex = animValue.ceil();
    final progress = animValue - fromIndex;

    // 弹性曲线：前半段快速拉伸，后半段缓慢收缩
    double width;
    double left;

    if (progress < 0.5) {
      // 前半段：从起点向终点拉伸
      final stretchProgress = progress * 2; // 0 -> 1
      width = itemWidth + stretchProgress * (toIndex - fromIndex) * step;
      left = start + fromIndex * step;
    } else {
      // 后半段：从终点收缩到正常宽度
      final shrinkProgress = (progress - 0.5) * 2; // 0 -> 1
      width = itemWidth + (1 - shrinkProgress) * (toIndex - fromIndex) * step;
      left =
          start +
          fromIndex * step +
          shrinkProgress * (toIndex - fromIndex) * step;
    }

    // 计算高度
    final height = math.max(0.0, _effectiveBarHeight - 2 * _kBarPadding);

    return Positioned(
      left: left,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: _effectiveSelectedBgColor,
          borderRadius: BorderRadius.circular(context.tTheme.radiusRound),
        ),
      ),
    );
  }

  Widget _item(int index, double itemWidth) {
    var tabItemConfig = widget.navigationTabs[index];
    final itemHeight = math.max(0.0, _effectiveBarHeight - 2 * _kBarPadding);
    return Container(
      height: itemHeight,
      width: itemWidth,
      alignment: Alignment.center,
      child: _TTabBarItemWithBadge(
        basicType: widget._basicType,
        componentType: widget._componentType,
        selectionType: widget._selectionType,
        itemConfig: tabItemConfig,
        isSelected: index == _selectedIndex,
        itemHeight: itemHeight,
        itemWidth: itemWidth,
        selectedBgColor: _effectiveSelectedBgColor,
        unselectedBgColor: _effectiveUnselectedBgColor,
        iconTextLayout: widget.iconTextLayout,
        needInkWell: widget.needInkWell,
        showItemBackground:
            widget.indicatorAnimation == TTabBarIndicatorAnimation.none,
        onTap: () {
          _onTap(index);
        },
        onPopUpSelected: (value) {
          _popUpSelections[index] = value;
          tabItemConfig.popUpButtonConfig?.onSelected(value);
        },
        onLongPress: () {
          tabItemConfig.onLongPress?.call();
        },
      ),
    );
  }

  Widget _verticalDivider() {
    return Visibility(
      visible: widget._componentType != TTabBarItemStyle.label && widget.split,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(widget.navigationTabs.length - 1, (index) {
          return SizedBox(
            width: _effectiveDividerThickness,
            height: _effectiveDividerHeight,
            child: TInternalVerticalDivider(
              color: _effectiveDividerColor,
              thickness: _effectiveDividerThickness,
            ),
          );
        }),
      ),
    );
  }
}

/// 带徽标的底部标签栏单项
class _TTabBarItemWithBadge extends StatelessWidget {
  const _TTabBarItemWithBadge({
    required this.basicType,
    required this.componentType,
    required this.selectionType,
    required this.itemConfig,
    required this.isSelected,
    required this.itemHeight,
    required this.itemWidth,
    required this.onTap,
    required this.onPopUpSelected,
    required this.selectedBgColor,
    required this.unselectedBgColor,
    required this.iconTextLayout,
    this.onLongPress,
    this.needInkWell = false,
    this.showItemBackground = true,
  });

  /// tab基本类型
  final _TTabBarBasicType basicType;

  /// tab选中背景类型
  final TTabBarItemStyle componentType;

  /// tab 选中背景类型
  final TTabBarStyle selectionType;

  /// 单个tab的属性配置
  final TTabBarItemConfig itemConfig;

  /// 选中状态
  final bool isSelected;

  /// tab高度
  final double itemHeight;

  /// tab宽度
  final double itemWidth;

  /// 点击事件
  final GestureTapCallback onTap;

  /// 二级菜单项选中回调
  final ValueChanged<String> onPopUpSelected;

  /// 选中时背景颜色
  final Color? selectedBgColor;

  /// 未选中时背景颜色
  final Color? unselectedBgColor;

  /// 图文项内部排列方式。
  final TTabBarIconTextLayout iconTextLayout;

  /// 长按事件
  final GestureLongPressCallback? onLongPress;

  /// 是否需要水波纹效果
  final bool needInkWell;

  /// 是否显示 item 自身的背景（无动画模式下为 true，有动画模式下为 false）
  final bool showItemBackground;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: needInkWell ? null : () => handleTap(context),
      onLongPress: () {
        onLongPress?.call();
      },
      child: Container(
        height: itemHeight,
        alignment: Alignment.center,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // 只在无动画模式下显示 item 自身的背景
            if (showItemBackground && (isSelected || unselectedBgColor != null))
              Visibility(
                visible: componentType == TTabBarItemStyle.label,
                child: Container(
                  width: itemWidth,
                  height: itemHeight,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? selectedBgColor ?? context.tTheme.brandColorLight
                        : unselectedBgColor,
                    borderRadius: BorderRadius.circular(
                      context.tTheme.radiusRound,
                    ),
                  ),
                ),
              ),
            _buildItem(context),
          ],
        ),
      ),
    );
  }

  Widget _constructItem(BuildContext context) {
    Widget child = Container();
    if (basicType == _TTabBarBasicType.text) {
      child = _textItem(
        context,
        itemConfig,
        isSelected,
        context.tTheme.fontTitleMedium!,
      );
    }
    if (basicType == _TTabBarBasicType.expansionPanel) {
      if (itemConfig.popUpButtonConfig != null) {
        child = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TInternalIcon(
              TIcons.view_list,
              size: 16.0,
              color: isSelected
                  ? context.tTheme.brandColor
                  : context.tTheme.textColorPrimary,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: _textItem(
                context,
                itemConfig,
                isSelected,
                context.tTheme.fontTitleMedium!,
              ),
            ),
          ],
        );
      } else {
        child = _textItem(
          context,
          itemConfig,
          isSelected,
          context.tTheme.fontTitleMedium!,
        );
      }
    }
    if (basicType == _TTabBarBasicType.icon) {
      var selectedIcon = itemConfig.selectedIcon;
      var unSelectedIcon = itemConfig.unselectedIcon;
      child = TInternalIconTheme(
        data: IconThemeData(
          size: _kDefaultTabIconSize,
          color: isSelected
              ? context.tTheme.brandColor
              : context.tTheme.textColorPrimary,
        ),
        child: isSelected ? selectedIcon! : unSelectedIcon!,
      );
    }

    if (basicType == _TTabBarBasicType.iconText) {
      var selectedIcon = itemConfig.selectedIcon;
      var unSelectedIcon = itemConfig.unselectedIcon;
      final icon = TInternalIconTheme(
        data: IconThemeData(
          size: _kDefaultTabIconSize,
          color: isSelected
              ? context.tTheme.brandColor
              : context.tTheme.textColorPrimary,
        ),
        child: isSelected ? selectedIcon! : unSelectedIcon!,
      );
      final text = itemConfig.tabText?.isNotEmpty ?? false
          ? _textItem(
              context,
              itemConfig,
              isSelected,
              iconTextLayout == TTabBarIconTextLayout.inline
                  ? context.tTheme.fontBodyLarge!
                  : context.tTheme.fontBodyExtraSmall!,
              singleLine: iconTextLayout == TTabBarIconTextLayout.inline,
            )
          : const SizedBox.shrink();
      final badge = itemConfig.badge;
      if (iconTextLayout == TTabBarIconTextLayout.inline) {
        final content = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: _kInlineIconTextGap),
            Flexible(child: text),
          ],
        );
        return badge == null ? content : _attachBadge(context, badge, content);
      }
      final iconWithBadge = badge == null
          ? icon
          : _attachBadge(context, badge, icon);
      child = OverflowBox(
        fit: OverflowBoxFit.deferToChild,
        alignment: Alignment.center,
        minHeight: 0,
        maxHeight: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [iconWithBadge, text],
        ),
      );
      return child;
    }

    final badge = itemConfig.badge;
    if (badge == null) {
      return child;
    }
    return _attachBadge(context, badge, child);
  }

  Widget _attachBadge(BuildContext context, TBadgeConfig badge, Widget child) {
    return TBadgeFromConfig(
      config: badge,
      fallbackOffset: basicType == _TTabBarBasicType.text
          ? resolveBadgeFallbackOffset(
              context,
              _kTextBadgeOffset,
              alignment: badge.alignment,
            )
          : null,
      child: child,
    );
  }

  Widget _textItem(
    BuildContext context,
    TTabBarItemConfig config,
    bool isSelected,
    Font font, {
    bool singleLine = false,
  }) {
    return TTextStyled(
      config.tabText ?? '',
      centerLeading: true,
      maxLines: singleLine ? 1 : null,
      overflow: singleLine ? TextOverflow.ellipsis : null,
      style: TTextResolve.resolve(
        context: context,
        defaults: TextStyle(
          fontSize: font.size,
          height: font.height,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          color: isSelected
              ? context.tTheme.brandColor
              : context.tTheme.textColorPrimary,
        ),
        style: isSelected
            ? config.selectTabTextStyle
            : config.unselectTabTextStyle,
      ),
    );
  }

  StatelessWidget _buildItem(BuildContext context) {
    var isInOrOutCapsule =
        componentType == TTabBarItemStyle.label ||
        selectionType == TTabBarStyle.capsule;

    var child = Container(
      alignment: Alignment.center,
      color: Colors.transparent,
      child: _constructItem(context),
    );

    if (!needInkWell) {
      return child;
    }
    return TInternalMaterial(
      color: Colors.transparent,
      shape: isInOrOutCapsule
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.tTheme.radiusRound),
            )
          : null,
      child: TInternalInkWell(
        customBorder: isInOrOutCapsule
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.tTheme.radiusRound),
              )
            : null,
        splashFactory: InkRipple.splashFactory,
        splashColor: selectedBgColor ?? context.tTheme.brandColorLight,
        highlightColor: selectedBgColor ?? context.tTheme.brandColorLight,
        onTap: () => handleTap(context),
        child: child,
      ),
    );
  }

  void handleTap(BuildContext context) {
    onTap.call();

    final popUpButtonConfig = itemConfig.popUpButtonConfig;
    if (popUpButtonConfig != null &&
        (popUpButtonConfig.expandOnTap || isSelected)) {
      final navigator = Navigator.of(context);
      final capturedThemes = InheritedTheme.capture(
        from: context,
        to: navigator.context,
      );
      navigator.push<void>(
        _TabBarPopupRoute(
          barrierLabel: MaterialLocalizations.of(
            context,
          ).modalBarrierDismissLabel,
          child: capturedThemes.wrap(
            _TabBarPopupDialog(
              math.max(
                _kDefaultMenuMinWidth,
                itemWidth - _kDefaultMenuItemWidthShrink,
              ),
              btnContext: context,
              config: popUpButtonConfig.popUpDialogConfig,
              items: popUpButtonConfig.items,
              onClickMenu: onPopUpSelected,
            ),
          ),
        ),
      );
    }
  }
}

/// 展开项配置
class TTabBarPopUpBtnConfig {
  TTabBarPopUpBtnConfig({
    required this.items,

    /// 已废弃，此为兼容入口。请使用 [onSelected]；将在 2.0.0 删除。
    @Deprecated('Use onSelected instead. Deprecated in 1.1.0; remove in 2.0.0.')
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSelected,
    this.expandOnTap = true,
    this.popUpDialogConfig,
  }) : _onSelected = onSelected,
       _onChanged =
           onSelected ??
           onChanged ??
           (throw ArgumentError('onSelected is required.')),
       assert(() {
         if (popUpDialogConfig != null) {
           if ((popUpDialogConfig.arrowHeight != null &&
                   popUpDialogConfig.arrowHeight! <= 0.0) ||
               (popUpDialogConfig.arrowWidth != null &&
                   popUpDialogConfig.arrowWidth! <= 0.0)) {
             throw FlutterError(
               '[TTabBarPopUpBtnConfig] arrowHeight or arrowHeight can '
               'not set less than or equal to zero',
             );
           }
         }
         return true;
       }());

  /// 选项list
  final List<TTabBarMenuItem> items;

  /// 点击未选中的标签项时是否立即展开二级菜单，默认 true。
  ///
  /// 设为 false 时，首次点击只切换标签并触发 [onSelected]（上次选择的菜单项；
  /// 没有则第一项），再次点击当前已选中的标签才会展开二级菜单。
  final bool expandOnTap;

  /// 选择菜单项时同步触发，包含重复选择；不改变主标签值。
  /// 自动关闭菜单前通知。
  /// 须提供本参数或旧参数 `onChanged`，同时提供时本参数优先。
  // ignore: deprecated_member_use_from_same_package
  ValueChanged<String> get onSelected => _onSelected ?? onChanged;

  final ValueChanged<String>? _onSelected;
  final ValueChanged<String> _onChanged;

  /// 已废弃，此为兼容入口。请使用 [onSelected]；将在 2.0.0 删除。
  @Deprecated('Use onSelected instead. Deprecated in 1.1.0; remove in 2.0.0.')
  ValueChanged<String> get onChanged => _onChanged;

  /// 弹窗UI配置
  final TTabBarPopUpShapeConfig? popUpDialogConfig;
}

/// 弹窗UI配置
class TTabBarPopUpShapeConfig {
  TTabBarPopUpShapeConfig({
    this.popUpWidth,
    double? popUpItemHeight,
    this.backgroundColor,
    this.radius,
    this.arrowWidth,
    this.arrowHeight,
  }) : _adaptiveItemHeight = popUpItemHeight == null,
       popUpItemHeight = popUpItemHeight ?? _kDefaultMenuItemHeight;

  final bool _adaptiveItemHeight;

  /// 弹窗宽度。
  ///
  /// 不设置时使用 `max(107, 标签项宽度 - 20)`；显式设置时覆盖该默认值。
  final double? popUpWidth;

  /// 单个选项高度；所有选项等高。未设置时至少 48，可随内置文字或自定义内容增长。
  /// 自适应菜单超过视口时可纵向滚动。
  /// 显式数值保持固定；构造后的默认公开值仍为 48。
  final double? popUpItemHeight;

  /// 弹窗背景颜色
  final Color? backgroundColor;

  /// 弹层面板圆角。
  ///
  /// 不设置时使用当前 TDesign 主题的 `radiusDefault`（默认 6 逻辑像素）；
  /// 显式设置时覆盖主题默认值。
  final double? radius;

  /// 箭头宽度 默认13.5
  final double? arrowWidth;

  /// 箭头高度 默认8
  final double? arrowHeight;
}

/// 弹窗菜单item
class TTabBarMenuItem extends StatelessWidget {
  const TTabBarMenuItem({
    super.key,
    this.itemWidget,
    required this.value,
    this.alignment = AlignmentDirectional.center,
  });

  /// 自定义选项内容；优先于 value 的内置文案。
  ///
  /// 子树默认使用菜单文案样式；显式文字样式和内部更近的局部主题优先。
  /// 不强制行数或省略。未设置 popUpItemHeight 时参与等高自适应，
  /// 显式高度保持固定；内容仍须遵守有限宽度等布局约束。
  final Widget? itemWidget;

  /// 选项值
  final String value;

  /// 对齐方式
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final label = TTextStyled(
      value,
      centerLeading: true,
      style: TTextResolve.resolve(
        context: context,
        defaults: TextStyle(
          fontSize: context.tTheme.fontBodyLarge?.size ?? 16,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
    return Container(
      constraints: const BoxConstraints(minHeight: _kMenuItemMinHeight),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.tTheme.radiusDefault),
      ),
      alignment: alignment,
      child: itemWidget == null
          ? label
          : TTextStyleScope(
              style: label.getTextStyle(context),
              child: itemWidget!,
            ),
    );
  }
}

/// 弹出菜单路由
class _TabBarPopupRoute extends PopupRoute<void> {
  /// 子内容
  final Widget child;

  /// 弹窗屏障无障碍文案
  final String? _barrierLabel;

  _TabBarPopupRoute({required this.child, String? barrierLabel})
    : _barrierLabel = barrierLabel;

  @override
  Color? get barrierColor => Colors.transparent;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => _barrierLabel;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return child;
  }

  @override
  Duration get transitionDuration => _kPopupMenuDuration;
}

/// 弹出菜单对话框
class _TabBarPopupDialog extends StatefulWidget {
  /// 按钮context
  final BuildContext btnContext;

  /// 点击事件
  final ValueChanged<String> onClickMenu;

  /// 弹窗选项列表
  final List<TTabBarMenuItem> items;

  /// 弹窗配置
  final TTabBarPopUpShapeConfig? config;

  /// 默认弹窗宽度
  final double defaultPopUpWidth;

  const _TabBarPopupDialog(
    this.defaultPopUpWidth, {
    required this.btnContext,
    required this.onClickMenu,
    required this.items,
    required this.config,
  });

  @override
  _TabBarPopupDialogState createState() => _TabBarPopupDialogState();
}

class _TabBarPopupDialogState extends State<_TabBarPopupDialog> {
  RenderBox? button;
  RenderBox? overlay;
  RelativeRect? position;
  Size? size;

  void _selectItem(String value) {
    final route = ModalRoute.of(context);
    final navigator = route?.navigator;
    widget.onClickMenu(value);
    // The callback can navigate, close this menu, or remove its owner.
    // Close only this route without reading context after the callback.
    if (route == null ||
        navigator == null ||
        !navigator.mounted ||
        !route.isActive) {
      return;
    }
    if (route.isCurrent) {
      navigator.pop();
    } else {
      navigator.removeRoute(route);
    }
  }

  @override
  void initState() {
    super.initState();
    if (!widget.btnContext.mounted) {
      return;
    }
    final buttonRenderObject = widget.btnContext.findRenderObject();
    final overlayState = Overlay.maybeOf(widget.btnContext);
    final overlayRenderObject = overlayState?.context.findRenderObject();
    if (buttonRenderObject is! RenderBox || overlayRenderObject is! RenderBox) {
      return;
    }
    if (!buttonRenderObject.attached || !overlayRenderObject.attached) {
      return;
    }
    button = buttonRenderObject;
    size = button!.size;
    overlay = overlayRenderObject;
    position = RelativeRect.fromRect(
      Rect.fromPoints(
        button!.localToGlobal(Offset.zero, ancestor: overlay),
        button!.localToGlobal(Offset.zero, ancestor: overlay),
      ),
      Offset.zero & overlay!.size,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (position == null || size == null || widget.items.isEmpty) {
      return const SizedBox.shrink();
    }
    // Arbitrary custom content is measured by layout, not by guessing its text.
    if ((widget.config?._adaptiveItemHeight ?? true) &&
        widget.items.any((item) => item.itemWidget != null)) {
      return _buildAdaptiveCustomPopup(context);
    }
    var popUpItemHeight =
        widget.config?.popUpItemHeight ?? _kDefaultMenuItemHeight;
    var popUpItemWidth = widget.config?.popUpWidth ?? widget.defaultPopUpWidth;
    if (widget.config?._adaptiveItemHeight ?? true) {
      for (final item in widget.items) {
        if (item.itemWidget != null) {
          continue;
        }
        final style = TTextResolve.resolve(
          context: context,
          defaults: TextStyle(
            fontSize: context.tTheme.fontBodyLarge?.size ?? 16,
            fontWeight: FontWeight.w400,
          ),
        );
        popUpItemHeight = math.max(
          popUpItemHeight,
          TTextStyled(
            item.value,
            centerLeading: true,
            style: style,
          ).naturalSize(context, maxWidth: popUpItemWidth).height,
        );
      }
    }
    var menuItems = widget.items
        .map(
          (e) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _selectItem(e.value);
            },
            child: SizedBox(height: popUpItemHeight, child: e),
          ),
        )
        .toList();

    // 计算弹窗整体高度（含箭头），用于将其约束在视口内避免被裁切到屏幕外
    final popUpPanelHeight =
        popUpItemHeight * widget.items.length +
        (widget.config?.arrowHeight ?? _kArrowHeight);
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final rawTop =
        position!.top -
        popUpPanelHeight -
        _kPopupButtonPadding -
        _kPopupArrowGap;
    final maxTop = screenHeight - popUpPanelHeight - _kPopupViewportPadding;
    final safeTop = rawTop.clamp(
      _kPopupViewportPadding,
      maxTop < _kPopupViewportPadding ? _kPopupViewportPadding : maxTop,
    );
    final rawLeft = position!.left + (size!.width - popUpItemWidth) / 2;
    final maxLeft = screenWidth - popUpItemWidth - _kPopupViewportPadding;
    final safeLeft = rawLeft.clamp(
      _kPopupViewportPadding,
      maxLeft < _kPopupViewportPadding ? _kPopupViewportPadding : maxLeft,
    );

    return TInternalMaterial(
      type: MaterialType.transparency,
      child: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Stack(
          children: <Widget>[
            Container(
              width: screenWidth,
              height: screenHeight,
              color: Colors.transparent,
            ),
            Positioned(
              top: safeTop,
              left: safeLeft,
              child: Container(
                width: popUpItemWidth,
                height:
                    popUpItemHeight * widget.items.length +
                    (widget.config?.arrowHeight ?? _kArrowHeight),
                decoration: BoxDecoration(boxShadow: context.tTheme.shadow3),
                child: CustomPaint(
                  painter: _TabBarPanelPainter(
                    config: widget.config,
                    backgroundColor:
                        widget.config?.backgroundColor ??
                        context.tTheme.bgColorContainer,
                    radius:
                        widget.config?.radius ?? context.tTheme.radiusDefault,
                  ),
                  child: Container(
                    alignment: Alignment.topCenter,
                    height: popUpItemHeight * widget.items.length,
                    child: Container(
                      constraints: BoxConstraints(
                        maxHeight: popUpItemHeight * widget.items.length,
                      ),
                      child: Stack(
                        children: [
                          Column(children: menuItems),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(
                              widget.items.length - 1,
                              (index) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                ),
                                child: TInternalDivider(
                                  thickness: 0.5,
                                  height: 0.5,
                                  color: context.tTheme.componentStroke,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdaptiveCustomPopup(BuildContext context) {
    final viewport = MediaQuery.of(context).size;
    final width = widget.config?.popUpWidth ?? widget.defaultPopUpWidth;
    final arrowHeight = widget.config?.arrowHeight ?? _kArrowHeight;
    final maxPanelHeight = math.max(
      arrowHeight,
      viewport.height - 2 * _kPopupViewportPadding,
    );
    return TInternalMaterial(
      type: MaterialType.transparency,
      child: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: ColoredBox(
          color: Colors.transparent,
          child: CustomSingleChildLayout(
            delegate: _TabBarCustomPopupPosition(
              anchor: Offset(position!.left + size!.width / 2, position!.top),
              width: width,
              maxHeight: maxPanelHeight,
            ),
            child: Container(
              decoration: BoxDecoration(boxShadow: context.tTheme.shadow3),
              child: CustomPaint(
                painter: _TabBarPanelPainter(
                  config: widget.config,
                  backgroundColor:
                      widget.config?.backgroundColor ??
                      context.tTheme.bgColorContainer,
                  radius: widget.config?.radius ?? context.tTheme.radiusDefault,
                ),
                child: Padding(
                  padding: EdgeInsets.only(bottom: arrowHeight),
                  child: SingleChildScrollView(
                    primary: false,
                    child: _TabBarEqualMenuRows(
                      dividerColor: context.tTheme.componentStroke,
                      children: widget.items
                          .map(
                            (item) => GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                _selectItem(item.value);
                              },
                              child: item,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 带下箭头的展开panel
class _TabBarPanelPainter extends CustomPainter {
  /// 弹出面板形状配置
  final TTabBarPopUpShapeConfig? config;

  /// 背景颜色
  final Color backgroundColor;

  /// 已解析的弹层圆角。
  final double radius;

  _TabBarPanelPainter({
    this.config,
    required this.backgroundColor,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint()
      ..isAntiAlias = true
      ..color = backgroundColor
      ..style = PaintingStyle.fill;
    var path = Path();
    var panelWidth = size.width;
    var panelHeight = size.height - (config?.arrowHeight ?? _kArrowHeight);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, panelWidth, panelHeight),
        Radius.circular(radius),
      ),
      paint,
    );

    /// 下方箭头
    if (config?.arrowWidth != 0.0 && config?.arrowHeight != 0.0) {
      var left = (panelWidth - _kArrowWidth) / 2;
      var right = (panelWidth + _kArrowWidth) / 2;
      var bottom = panelHeight + _kArrowHeight;
      if (config?.arrowWidth != null) {
        left = (panelWidth - config!.arrowWidth!) / 2;
        right = (panelWidth + config!.arrowWidth!) / 2;
      }
      if (config?.arrowHeight != null) {
        bottom = panelHeight + config!.arrowHeight!;
      }

      path.moveTo(left, panelHeight);
      path.lineTo(panelWidth / 2, bottom);
      path.lineTo(right, panelHeight);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TabBarPanelPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.config != config ||
        oldDelegate.radius != radius;
  }
}

// Position from the actual laid-out panel size, including custom rows and scrolling.
class _TabBarCustomPopupPosition extends SingleChildLayoutDelegate {
  const _TabBarCustomPopupPosition({
    required this.anchor,
    required this.width,
    required this.maxHeight,
  });

  final Offset anchor;
  final double width;
  final double maxHeight;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(minWidth: width, maxWidth: width, maxHeight: maxHeight);

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    (anchor.dx - childSize.width / 2).clamp(
      _kPopupViewportPadding,
      math.max(
        _kPopupViewportPadding,
        size.width - childSize.width - _kPopupViewportPadding,
      ),
    ),
    (anchor.dy - childSize.height - _kPopupButtonPadding - _kPopupArrowGap)
        .clamp(
          _kPopupViewportPadding,
          math.max(
            _kPopupViewportPadding,
            size.height - childSize.height - _kPopupViewportPadding,
          ),
        ),
  );

  @override
  bool shouldRelayout(_TabBarCustomPopupPosition oldDelegate) =>
      anchor != oldDelegate.anchor ||
      width != oldDelegate.width ||
      maxHeight != oldDelegate.maxHeight;
}

class _TabBarEqualMenuRows extends MultiChildRenderObjectWidget {
  const _TabBarEqualMenuRows({
    required this.dividerColor,
    required super.children,
  });

  final Color dividerColor;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTabBarEqualMenuRows(dividerColor);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTabBarEqualMenuRows renderObject,
  ) {
    renderObject.dividerColor = dividerColor;
  }
}

class _TabBarMenuParentData extends ContainerBoxParentData<RenderBox> {}

// Measure mounted children at natural height, then align the row heights.
// Stateful builders are not duplicated for offstage or intrinsic measurement.
class _RenderTabBarEqualMenuRows extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TabBarMenuParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TabBarMenuParentData> {
  _RenderTabBarEqualMenuRows(this._dividerColor);

  Color _dividerColor;
  double _rowHeight = _kDefaultMenuItemHeight;

  Color get dividerColor => _dividerColor;

  set dividerColor(Color value) {
    if (value == _dividerColor) {
      return;
    }
    _dividerColor = value;
    markNeedsPaint();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TabBarMenuParentData) {
      child.parentData = _TabBarMenuParentData();
    }
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    _rowHeight = _kDefaultMenuItemHeight;
    var child = firstChild;
    while (child != null) {
      child.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      _rowHeight = math.max(_rowHeight, child.size.height);
      child = childAfter(child);
    }
    var top = 0.0;
    child = firstChild;
    while (child != null) {
      child.layout(
        // A loose upper height keeps child updates visible to this parent.
        BoxConstraints(minWidth: width, maxWidth: width, minHeight: _rowHeight),
        parentUsesSize: true,
      );
      (child.parentData! as _TabBarMenuParentData).offset = Offset(0, top);
      top += _rowHeight;
      child = childAfter(child);
    }
    size = constraints.constrain(Size(width, top));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
    final paint = Paint()
      ..color = _dividerColor
      ..strokeWidth = 0.5;
    for (var index = 1; index < childCount; index++) {
      final y = offset.dy + index * _rowHeight;
      context.canvas.drawLine(
        Offset(offset.dx + 8, y),
        Offset(offset.dx + size.width - 8, y),
        paint,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
