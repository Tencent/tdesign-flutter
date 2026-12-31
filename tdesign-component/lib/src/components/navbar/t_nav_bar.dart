import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter_icons/tdesign_flutter_icons.dart' show TIcons;

import '../../theme/t_colors.dart';
import '../../theme/t_font_family.dart';
import '../../theme/t_fonts.dart';
import '../../theme/t_internal_material.dart';
import '../../theme/t_spacers.dart';
import '../../theme/t_theme.dart';
import '../text/t_text_label_slot.dart';
import '../text/t_text_style_scope.dart';
import 't_nav_bar_theme_data.dart';

class TNavBar extends StatelessWidget implements PreferredSizeWidget {
  const TNavBar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.centerTitle = true,
    this.useDefaultBack = false,
    this.onBack,
    this.belowTitleWidget,
    this.flexibleSpace,
    this.height = 48,
    this.useBorderStyle = false,
    this.useSafeArea = false,
  });

  /// 标题控件。
  ///
  /// 文本标题可传入 `Text('标题')` 或 `TText('标题')`。
  /// 默认使用 NavBar 的标题字体和标题颜色，单行显示，横向超出时省略。
  /// 与 Flutter AppBar 一致，标题子树的继承字号最多放大至 1.34 倍，导航栏不自动增高。
  /// 标题自身的 textScaler 或内部 MediaQuery 可覆盖限制；需要时用已有 height 预留空间。
  /// 显式字体度量、段落配置及复合标题保留调用方控制。
  /// 标题自身的显式文本样式优先；仅设置部分字段时，其余字段使用标题默认值。
  /// 复合标题内部可通过更近的 TTextThemeData 区分主副标题样式。
  /// 外层通用 TTextThemeData 的同名字段由本槽默认覆盖；需保持旧外观时显式指定。
  final Widget? title;

  /// 左侧操作项（对齐 AppBar.leading）
  final List<TNavBarItem>? leading;

  /// 右侧操作项（对齐 AppBar.actions）
  final List<TNavBarItem>? actions;

  /// 标题是否居中
  final bool centerTitle;

  /// 是否使用默认的返回按钮，默认不显示
  final bool useDefaultBack;

  /// 默认返回按钮的点击事件。
  ///
  /// 仅在 [useDefaultBack] 为 true 时生效。提供该回调时，由调用方完全接管返回
  /// 行为；未提供时，默认返回按钮会执行 [Navigator.maybePop]。
  final VoidCallback? onBack;

  /// NavBar 标题区域下方的 Widget。
  ///
  /// 该内容位于 [height] 所定义的内容高度内；内容较高时，调用方需要同步增大
  /// [height]，避免挤压标题栏。
  final Widget? belowTitleWidget;

  /// 固定背景 Widget。
  ///
  /// 位于导航栏内容下层；若 Theme 的背景色完全不透明，背景内容不会透出。
  final Widget? flexibleSpace;

  /// 导航栏内容高度，默认 48，同时作为 preferredSize 的高度来源。
  /// 不随系统字号自动增长；文字较大时可通过该参数预留空间。
  final double height;

  /// 是否使用边框模式
  final bool useBorderStyle;

  /// 是否避让顶部系统安全区。
  ///
  /// 默认为 false。仅当导航栏直接位于页面顶部且外层未处理安全区时开启。
  /// 开启后，安全区高度只计入实际渲染高度，不计入 [preferredSize]；
  /// [height] 始终表示导航栏内容高度。
  final bool useSafeArea;

  @override
  Size get preferredSize => Size.fromHeight(height);

  TNavBarThemeData _themeData(BuildContext context) =>
      Theme.of(context).extension<TNavBarThemeData>() ??
      const TNavBarThemeData();

  // 组件 Theme 未配置时直接回退 TDesign Token。

  Color _effectiveTitleColor(BuildContext context) =>
      _themeData(context).titleColor ?? context.tTheme.textColorPrimary;

  Color _effectiveBackIconColor(BuildContext context) =>
      _themeData(context).backIconColor ?? context.tTheme.textColorPrimary;

  Color _effectiveBackgroundColor(BuildContext context) =>
      _themeData(context).backgroundColor ?? context.tTheme.bgColorContainer;

  EdgeInsetsGeometry _effectivePadding(BuildContext context) =>
      _themeData(context).padding ??
      EdgeInsets.symmetric(horizontal: context.tTheme.spacer2, vertical: 4.0);

  double _effectiveTitleMargin(BuildContext context) =>
      _themeData(context).titleMargin ?? 16;

  double _effectiveOpacity(BuildContext context) =>
      _themeData(context).opacity ?? 1.0;

  TNavBarBorder _effectiveBorder(BuildContext context) =>
      _themeData(context).border ?? const TNavBarBorder();

  List<BoxShadow>? _effectiveBoxShadow(BuildContext context) =>
      _themeData(context).boxShadow;

  Widget _addBorder(BuildContext context, List<Widget> items) {
    var border = _effectiveBorder(context);
    var borderColor = border.color ?? context.tTheme.componentStroke;
    var children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      children.add(items[i]);
      if (useBorderStyle && i != items.length - 1) {
        children.add(
          Container(width: border.width, height: 16.0, color: borderColor),
        );
      }
    }
    var child = Row(mainAxisSize: MainAxisSize.min, children: children);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(border.radius),
        border: Border.all(color: borderColor, width: border.width),
      ),
      padding: border.padding ?? const EdgeInsets.symmetric(horizontal: 4.0),
      child: child,
    );
  }

  Widget _buildBackButton(BuildContext context) {
    var iconColor = _effectiveBackIconColor(context);
    final item = TNavBarItem(
      icon: TIcons.chevron_left,
      iconSize: 24.0,
      iconColor: iconColor,
      onTap: () {
        if (onBack != null) {
          onBack!();
        } else {
          Navigator.maybePop(context);
        }
      },
    );
    return _buildItem(context, item, isLeading: true);
  }

  Widget _buildItem(
    BuildContext context,
    TNavBarItem item, {
    required bool isLeading,
  }) {
    final isDisabled = item.onTap == null;
    final child = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: item.onTap,
      child: Padding(
        padding:
            item.padding ??
            (isLeading
                ? EdgeInsets.only(right: context.tTheme.spacer)
                : EdgeInsets.only(left: context.tTheme.spacer)),
        child:
            item.customWidget ??
            TInternalIcon(
              item.icon,
              size: item.iconSize,
              color: isDisabled
                  ? context.tTheme.textColorDisabled
                  : item.iconColor,
            ),
      ),
    );
    return Semantics(
      enabled: !isDisabled,
      child: isDisabled && item.customWidget != null
          ? Opacity(opacity: 0.4, child: child)
          : child,
    );
  }

  Widget _buildTitleBarItems(BuildContext context, bool isLeading) {
    var barItems = (isLeading ? leading : actions) ?? [];
    var children = barItems
        .map((item) => _buildItem(context, item, isLeading: isLeading))
        .toList();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLeading && useDefaultBack) _buildBackButton(context),
        if (children.isNotEmpty)
          useBorderStyle
              ? _addBorder(context, children)
              : Row(mainAxisSize: MainAxisSize.min, children: children),
      ],
    );
  }

  TextStyle _getTitleStyle(BuildContext context) {
    final titleColor = _effectiveTitleColor(context);
    final tokenFont = context.tTheme.fontTitleLarge;

    return TextStyle(
      fontSize: tokenFont?.size,
      height: tokenFont?.height,
      color: titleColor,
      fontWeight: tokenFont?.fontWeight,
      decoration: TextDecoration.none,
      fontFamily: context.tTheme.fontFamily?.flutterFontFamily,
      package: null,
    );
  }

  Widget _getTitleWidget(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.34,
      child: ClipRect(
        child: OverflowBox(
          fit: OverflowBoxFit.deferToChild,
          minHeight: 0,
          maxHeight: double.infinity,
          child: TTextStyleScope(
            style: _getTitleStyle(context),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: TTextLabelSlot(child: title ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }

  Widget _getNavbarChild(BuildContext context) {
    final Widget toolbar = NavigationToolbar(
      leading: _buildTitleBarItems(context, true),
      middle: _getTitleWidget(context),
      trailing: _buildTitleBarItems(context, false),
      middleSpacing: _effectiveTitleMargin(context),
      centerMiddle: centerTitle,
    );
    if (belowTitleWidget == null) {
      return toolbar;
    }
    var children = <Widget>[Expanded(child: toolbar)];
    children.add(belowTitleWidget!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  @override
  Widget build(BuildContext context) {
    var effectiveBackgroundColor = _effectiveBackgroundColor(context);
    if (effectiveBackgroundColor != Colors.transparent) {
      effectiveBackgroundColor = effectiveBackgroundColor.withValues(
        alpha: _effectiveOpacity(context),
      );
    }

    final paddingTop = useSafeArea ? MediaQuery.paddingOf(context).top : 0.0;
    var effectivePadding = _effectivePadding(context);
    Widget appBar = Container(
      clipBehavior: Clip.hardEdge,
      height: height + paddingTop,
      padding: effectivePadding.add(EdgeInsets.only(top: paddingTop)),
      decoration: BoxDecoration(
        color: effectiveBackgroundColor,
        boxShadow: _effectiveBoxShadow(context),
      ),
      child: _getNavbarChild(context),
    );
    if (flexibleSpace != null) {
      appBar = Stack(
        fit: StackFit.passthrough,
        children: <Widget>[flexibleSpace!, appBar],
      );
    }

    return appBar;
  }
}

/// NavBar 操作项
class TNavBarItem {
  /// 图标
  final IconData? icon;

  /// 图标颜色
  final Color? iconColor;

  /// 点击回调；`null` 表示禁用
  final VoidCallback? onTap;

  /// 图标尺寸，默认 24；显式传入 null 时由当前 [IconTheme] 决定。
  final double? iconSize;

  /// 内部填充
  final EdgeInsetsGeometry? padding;

  /// 自定义组件，优先级高于 icon，可以是任意 Widget
  final Widget? customWidget;

  const TNavBarItem({
    this.icon,
    this.iconColor,
    this.onTap,
    this.iconSize = 24.0,
    this.padding,
    this.customWidget,
  });
}
