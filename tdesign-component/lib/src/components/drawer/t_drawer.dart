import 'package:flutter/material.dart';

import '../../theme/t_colors.dart';
import '../../theme/t_fonts.dart';
import '../../theme/t_internal_material.dart';
import '../../theme/t_sizes.dart';
import '../../theme/t_theme.dart';
import '../popup/t_popup.dart';
import '../text/t_text_resolve.dart';
import '../text/t_text_style_scope.dart';
import '../text/t_text_styled.dart';
import 't_drawer_theme_data.dart';

part 't_drawer_content.dart';

/// 抽屉方向。
enum TDrawerPlacement {
  /// 从左侧滑出。
  left,

  /// 从右侧滑出。
  right,
}

class TDrawer extends StatelessWidget {
  const TDrawer({
    super.key,
    this.showDivider = true,
    this.footer,
    this.items,
    this.enableFeedback = true,
    this.showLastDivider = true,
    this.title,
    @Deprecated('Use onItemTap instead. Deprecated in 1.1.0; remove in 2.0.0.')
    TDrawerItemClickCallback? onItemClick,
    TDrawerItemTapCallback? onItemTap,
    this.child,
  }) : _onItemTap = onItemTap,
       _onItemClick = onItemTap ?? onItemClick;

  /// 是否显示菜单项分隔线，默认 true。
  final bool showDivider;

  /// 抽屉的底部
  final Widget? footer;

  /// 抽屉里的列表项
  final List<TDrawerItem>? items;

  /// 点击时是否显示背景按压反馈，默认 true。
  final bool enableFeedback;

  /// 是否显示最后一行分隔线，默认 true。
  final bool showLastDivider;

  /// 自定义内容，优先级高于[items]/[footer]/[title]
  final Widget? child;

  /// 抽屉的标题组件
  final Widget? title;

  /// 点击抽屉里的列表项触发。
  /// 与旧参数同时提供时优先使用本参数。
  // ignore: deprecated_member_use_from_same_package
  TDrawerItemTapCallback? get onItemTap => _onItemTap ?? onItemClick;

  final TDrawerItemTapCallback? _onItemTap;
  final TDrawerItemTapCallback? _onItemClick;

  /// 已废弃，此为兼容入口。请使用 [onItemTap]；将在 2.0.0 删除。
  @Deprecated('Use onItemTap instead. Deprecated in 1.1.0; remove in 2.0.0.')
  TDrawerItemClickCallback? get onItemClick => _onItemClick;

  @override
  Widget build(BuildContext context) {
    // 按原顺序读取可覆写的属性，child 仍在 title 和 onItemTap 之前求值。
    final drawerShowDivider = showDivider;
    final drawerEnableFeedback = enableFeedback;
    final drawerFooter = footer;
    final drawerItems = items;
    final drawerShowLastDivider = showLastDivider;
    final drawerChild = child;
    return _TDrawerContent(
      showDivider: drawerShowDivider,
      enableFeedback: drawerEnableFeedback,
      footer: drawerFooter,
      items: drawerItems,
      showLastDivider: drawerShowLastDivider,
      title: title,
      onItemTap: onItemTap,
      child: drawerChild,
    );
  }
}

/// 通过 Popup 展示一个 [TDrawer]。
///
/// [drawer] 只描述抽屉内容；方向、蒙层、顶部偏移和生命周期由本函数负责。
/// [context] 用于查找承载抽屉浮层的 Navigator。
/// [placement] 控制抽屉从左侧或右侧滑出，默认从右侧滑出。
/// [showOverlay] 控制是否显示蒙层，默认 true。
/// [closeOnOverlayClick] 控制点击蒙层时是否关闭抽屉，默认 true。
/// [onOverlayClick] 在蒙层被点击时触发，不受是否自动关闭影响。
/// [topInset] 设置抽屉相对屏幕顶部的可选偏移，默认 0，必须大于或等于 0。
/// [useSafeArea] 控制浮层是否避让系统安全区域，默认 true。
/// [destroyOnClose] 沿用 1.0.0 的遮挡规则，默认 false：false 时保留被不透明路由遮挡的内容 State，true 时允许释放。
/// 两种取值均在关闭完成后销毁内容；不提供关闭后重开复用。
/// [onClose] 在抽屉浮层关闭后触发。
///
/// 返回的 [TDrawerHandle] 可用于查询显示状态或主动关闭抽屉。
///
/// ## 返回值
/// 已经发起打开的抽屉控制句柄，可用于查询状态与关闭抽屉。
TDrawerHandle showTDrawer(
  BuildContext context, {
  required TDrawer drawer,
  TDrawerPlacement placement = TDrawerPlacement.right,
  bool showOverlay = true,
  bool closeOnOverlayClick = true,
  VoidCallback? onOverlayClick,
  double? topInset,
  bool useSafeArea = true,
  bool destroyOnClose = false,
  VoidCallback? onClose,
}) {
  assert(topInset == null || topInset >= 0);
  final theme =
      Theme.of(context).extension<TDrawerThemeData>() ??
      const TDrawerThemeData();
  final popupPlacement = placement == TDrawerPlacement.right
      ? TPopupPlacement.right
      : TPopupPlacement.left;
  final popupInset = placement == TDrawerPlacement.right
      ? TPopupRightInset(top: topInset ?? 0)
      : TPopupLeftInset(top: topInset ?? 0);
  final handle = showDrawerPopupInternal(
    context,
    options: TPopupOptions(
      placement: popupPlacement,
      width: theme.width ?? 280,
      inset: popupInset,
      overlay: TPopupOverlayConfig(
        showOverlay: showOverlay,
        closeOnClick: closeOnOverlayClick,
        color: showOverlay ? null : Colors.transparent,
        onTap: onOverlayClick,
      ),
      destroyOnClose: destroyOnClose,
      useSafeArea: useSafeArea,
      // 抽屉按全高铺满，垂直安全区由内容层的 SafeArea 处理（issue #1225）。
      fullHeightSides: true,
      onClosed: onClose,
      child: drawer,
    ),
  );
  return TDrawerHandle._(handle);
}

/// [showTDrawer] 返回的抽屉生命周期控制句柄。
class TDrawerHandle {
  const TDrawerHandle._(this._handle);

  final TPopupHandle? _handle;

  /// 当前抽屉是否仍显示在路由中。
  bool get isShowing => _handle?.isShowing ?? false;

  /// 关闭当前抽屉；重复调用安全。
  void close() {
    _handle?.close();
  }
}
