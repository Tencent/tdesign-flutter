/// TDesign 弹出层（Popup）组件库。
///
/// 对外 API：
/// * [TPopup] — 命令式打开浮层
/// * [TPopupOptions] — 配置（推荐命名工厂）
/// * [TPopupHandle] — 显隐控制
/// * [TPopupPlacement]、[TPopupTrigger] — 方向与关闭来源
/// * [TPopupHeaderBuilder]、[TPopupSlotBuilder]、[TPopupVisibleChangeCallback] — 构建器类型
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show RenderConstrainedBox, SemanticsConfiguration;
import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart' show internal;

import '../../theme/t_colors.dart';
import '../../theme/t_fonts.dart';
import '../../theme/t_overlay_themes.dart';
import '../../theme/t_radius.dart';
import '../../theme/t_spacers.dart';
import '../../theme/t_theme.dart';
import '../drawer/t_drawer_theme_data.dart';
import '../text/t_text_style_scope.dart';
import 't_popup_theme_data.dart';

part '_popup_center_close.dart';
part '_popup_header.dart';
part '_popup_layout.dart';
part '_popup_retention.dart';
part '_popup_route.dart';
part '_popup_shell.dart';
part '_popup_tracker.dart';
part 't_popup_handle.dart';
part 't_popup_inset.dart';
part 't_popup_options.dart';
part 't_popup_types.dart';

final class TPopup {
  // 私有构造器：工具类仅暴露静态方法，无外部调用，标记为覆盖率例外（不可达死代码）。
  const TPopup._(); // coverage:ignore-line

  /// 创建独立会话并立即显示，返回 [TPopupHandle]，无需再调用 [TPopupHandle.open]。
  ///
  /// 重开原会话使用返回句柄的 [TPopupHandle.open]；更换配置需重新调用本方法。多次调用可叠加展示，不会自动关闭旧会话；参数与方向不匹配时抛出 [FlutterError]。
  ///
  /// [context] 用于查找 [Navigator] 并获取局部主题。
  ///
  /// [options] 浮层配置；创建句柄时合并 [context] 的 [TPopupThemeData]，重新打开不重新解析已合并的主题值。
  ///
  /// [navigatorContext] 承载浮层的导航上下文；未指定时使用 [context]。
  ///
  /// [useRootNavigator] 是否使用根 [Navigator]。
  ///
  /// ## 返回值
  ///
  /// 用于控制当前浮层的关闭、重新打开及状态查询。
  static TPopupHandle show(
    BuildContext context, {
    required TPopupOptions options,
    BuildContext? navigatorContext,
    bool useRootNavigator = false,
  }) => _show(
    context,
    options: options,
    navigatorContext: navigatorContext,
    useRootNavigator: useRootNavigator,
  );

  static TPopupHandle _show(
    BuildContext context, {
    required TPopupOptions options,
    BuildContext? navigatorContext,
    bool useRootNavigator = false,
    bool reusable = true,
    Color Function(BuildContext)? verticalSafeAreaColor,
  }) {
    final navContext = navigatorContext ?? context;
    final theme = Theme.of(context).extension<TPopupThemeData>();
    final themedWidth = switch (options.placement) {
      TPopupPlacement.left || TPopupPlacement.right => theme?.drawerWidth,
      TPopupPlacement.center => theme?.centerSize?.width,
      TPopupPlacement.top || TPopupPlacement.bottom => null,
    };
    final themedHeight = switch (options.placement) {
      TPopupPlacement.top || TPopupPlacement.bottom => theme?.edgeHeight,
      TPopupPlacement.center => theme?.centerSize?.height,
      TPopupPlacement.left || TPopupPlacement.right => null,
    };
    final resolvedOptions = options.copyWith(
      width: options.width ?? themedWidth,
      height: options.height ?? themedHeight,
      radius: options.radius ?? theme?.panelRadius,
      backgroundColor: options.backgroundColor ?? theme?.panelBackgroundColor,
      overlay: _resolveOverlay(options.overlay, theme),
      animationDuration:
          options.animationDuration ?? const Duration(milliseconds: 240),
    );
    final handle = TPopupHandle._(
      options: resolvedOptions,
      reusable: reusable,
      verticalSafeAreaColor: verticalSafeAreaColor,
      navigatorContext: navigatorContext,
      useRootNavigator: useRootNavigator,
      themeContext: context,
    );
    handle.open(navContext);
    return handle;
  }

  /// 将 theme 的 barrier 值合并进 overlay 配置。
  static TPopupOverlayConfig? _resolveOverlay(
    TPopupOverlayConfig? overlay,
    TPopupThemeData? theme,
  ) {
    final themeColor = theme?.barrierColor;
    if (overlay == null) {
      if (themeColor == null) {
        return null;
      }
      return TPopupOverlayConfig(color: themeColor);
    }
    if (overlay.color != null) {
      return overlay;
    }
    return TPopupOverlayConfig(
      showOverlay: overlay.showOverlay,
      color: overlay.color ?? themeColor,
      preventTap: overlay.preventTap,
      closeOnClick: overlay.closeOnClick,
      onTap: overlay.onTap,
    );
  }
}

// Package-internal bridge; excluded from tdesign_flutter.dart's public exports.
@internal
TPopupHandle showDrawerPopupInternal(
  BuildContext context, {
  required TPopupOptions options,
}) => TPopup._show(
  context,
  options: options,
  reusable: false,
  // Continue the Drawer theme's surface color through the shared Popup padding.
  verticalSafeAreaColor: (context) =>
      Theme.of(context).extension<TDrawerThemeData>()?.backgroundColor ??
      context.tTheme.bgColorContainer,
);
