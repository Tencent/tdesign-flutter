import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../theme/t_colors.dart';
import '../../theme/t_internal_material.dart';
import '../../theme/t_theme.dart';
import '../badge/t_badge.dart';
import '../loading/t_loading.dart';
import 't_sidebar_item.dart';
import 't_sidebar_theme_data.dart';
import 't_wrap_sidebar_item.dart';

class _SideBarItemData {
  _SideBarItemData({
    required this.value,
    required this.index,
    required this.key,
    this.disabled,
    this.icon,
    this.label,
    this.badge,
  });

  final int index;
  final int value;
  final GlobalKey key;
  final bool? disabled;
  final IconData? icon;
  final String? label;
  final TBadgeConfig? badge;
}

class TSideBar extends StatefulWidget {
  const TSideBar({
    super.key,
    required this.value,
    this.children = const [],
    this.onChanged,
    this.height,
    this.variant = TSideBarVariant.line,
    this.width = 103,
    this.loading = false,
    this.loadingWidget,
  }) : assert(width > 0),
       assert(height == null || height >= 0);

  /// 当前选中项值。
  final int value;

  /// 侧边栏项。
  final List<TSideBarItem> children;

  /// 选中值变化回调；为 null 时禁用整栏。
  final ValueChanged<int>? onChanged;

  /// 展示变体；属于组件实例的结构状态，不从 Theme 读取。
  final TSideBarVariant variant;

  /// 侧边栏宽度，默认 103。
  final double width;

  /// 高度；未设置时占满当前可用屏幕高度，不从 Theme 读取。
  final double? height;

  /// 是否展示加载态。
  final bool loading;

  /// 自定义加载态内容。
  final Widget? loadingWidget;

  @override
  State<TSideBar> createState() => _TSideBarState();
}

class _TSideBarState extends State<TSideBar> {
  static const _estimatedItemHeight = 56.0;

  late List<_SideBarItemData> displayChildren;
  int? currentValue;
  int? currentIndex;
  final _scrollerController = _SideBarScrollController();
  final Map<int, GlobalKey> _itemKeys = {};

  /// 每次滚动请求递增；旧请求发现编号过期后停止，避免继续滚向已失效的选中项。
  int _scrollRequest = 0;

  TSideBarThemeData _resolveTheme() {
    return Theme.of(context).extension<TSideBarThemeData>() ??
        const TSideBarThemeData();
  }

  void _syncSelectedValue(int value) {
    for (final item in displayChildren) {
      if (item.value == value) {
        currentValue = item.value;
        currentIndex = item.index;
        return;
      }
    }
    currentValue = null;
    currentIndex = null;
  }

  _SideBarItemData findSideItem(int value) {
    return displayChildren.where((element) => element.value == value).first;
  }

  void selectValue(int value, {bool needScroll = false}) {
    _SideBarItemData? item;
    for (final element in displayChildren) {
      if (element.value == value) {
        item = element;
      }
    }

    if (needScroll && item != null) {
      _scrollToItem(item);
    }
  }

  Future<void> _scrollToItem(_SideBarItemData item) async {
    final request = ++_scrollRequest;
    if (!_scrollerController.hasClients) {
      return;
    }
    final position = _scrollerController.position;
    position.cancelSelectionAnimation();
    if (position.isUserScrolling) {
      return;
    }
    final itemContext = item.key.currentContext;
    if (itemContext != null) {
      await _ensureItemVisible(itemContext);
      return;
    }

    // 延迟列表先按实际已布局项目的高度接近目标，避免字体增长后
    // 固定 56dp 估算停在错误位置；每次布局后再校正。
    for (var attempt = 0; attempt < displayChildren.length; attempt++) {
      if (!mounted ||
          !_scrollerController.hasClients ||
          _scrollerController.position != position ||
          position.isUserScrolling ||
          request != _scrollRequest) {
        return;
      }
      final resolved = item.key.currentContext;
      if (resolved != null) {
        // ignore: use_build_context_synchronously
        await _ensureItemVisible(resolved);
        return;
      }
      _SideBarItemData? nearest;
      RenderBox? box;
      for (final candidate in displayChildren) {
        final render = candidate.key.currentContext?.findRenderObject();
        if (render is RenderBox &&
            render.hasSize &&
            render.size.height > 0 &&
            (nearest == null ||
                (candidate.index - item.index).abs() <
                    (nearest.index - item.index).abs())) {
          nearest = candidate;
          box = render;
        }
      }
      final estimated = nearest == null || box == null
          ? item.index * _estimatedItemHeight
          : RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset +
                (item.index - nearest.index) * box.size.height;
      final target = estimated.clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      if (target == position.pixels) {
        return;
      }
      await position.runSelectionAnimation(
        () => position.animateTo(
          target,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeInOut,
        ),
      );
    }
  }

  Future<void> _ensureItemVisible(BuildContext context) {
    return _scrollerController.position.runSelectionAnimation(
      () => Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    getDisplayChildren();
    _syncSelectedValue(widget.value);
  }

  void getDisplayChildren() {
    _itemKeys.removeWhere((index, _) => index >= widget.children.length);
    displayChildren = widget.children
        .asMap()
        .entries
        .map(
          (entry) => _SideBarItemData(
            index: entry.key,
            key: _itemKeys.putIfAbsent(entry.key, GlobalKey.new),
            disabled: entry.value.disabled,
            value: entry.value.value,
            icon: entry.value.icon,
            label: entry.value.label,
            badge: entry.value.badge,
          ),
        )
        .toList();
  }

  void onSelect(_SideBarItemData item) {
    if (currentIndex == item.index) {
      return;
    }
    widget.onChanged?.call(item.value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = _resolveTheme();
    final selectedTextStyle = theme.selectedTextStyle;
    if (widget.loading) {
      if (widget.loadingWidget != null) {
        return widget.loadingWidget!;
      }
      return SizedBox(
        width: widget.width,
        height: widget.height ?? MediaQuery.of(context).size.height,
        child: const Align(
          child: TLoading(icon: TLoadingIcon.circle, size: 32),
        ),
      );
    }

    final sideBar = SizedBox(
      width: widget.width,
      height: widget.height ?? MediaQuery.of(context).size.height,
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        child: TInternalScrollScope(
          child: ListView.builder(
            physics: const ClampingScrollPhysics(),
            itemCount: displayChildren.length,
            controller: _scrollerController,
            itemBuilder: (BuildContext context, int index) {
              final ele = displayChildren[index];
              return TWrapSideBarItem(
                key: ele.key,
                variant: widget.variant,
                value: ele.value,
                icon: ele.icon,
                disabled: ele.disabled ?? false,
                label: ele.label ?? '',
                badge: ele.badge,
                textStyle: theme.textStyle,
                selected: currentIndex == ele.index,
                selectedTextStyle: selectedTextStyle,
                contentPadding: theme.contentPadding,
                topAdjacent:
                    currentIndex != null && currentIndex! + 1 == ele.index,
                bottomAdjacent:
                    currentIndex != null && currentIndex! - 1 == ele.index,
                selectedBgColor:
                    theme.selectedBgColor ?? context.tTheme.bgColorContainer,
                unSelectedBgColor:
                    theme.unSelectedBgColor ??
                    context.tTheme.bgColorSecondaryContainer,
                onTap: widget.onChanged == null ? null : () => onSelect(ele),
              );
            },
          ),
        ),
      ),
    );

    final isDisabled = widget.onChanged == null;
    return Semantics(
      enabled: !isDisabled,
      child: AnimatedOpacity(
        opacity: isDisabled ? 0.4 : 1,
        duration: const Duration(milliseconds: 150),
        child: AbsorbPointer(absorbing: isDisabled, child: sideBar),
      ),
    );
  }

  @override
  void didUpdateWidget(covariant TSideBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    getDisplayChildren();
    _syncSelectedValue(widget.value);
    if (oldWidget.value != widget.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          selectValue(widget.value, needScroll: true);
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollerController.dispose();
    super.dispose();
  }
}

class _SideBarScrollController extends ScrollController {
  @override
  _SideBarScrollPosition get position =>
      super.position as _SideBarScrollPosition;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _SideBarScrollPosition(
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );
}

class _SideBarScrollPosition extends ScrollPositionWithSingleContext {
  _SideBarScrollPosition({
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  ScrollActivity? _selectionActivity;

  bool get isUserScrolling =>
      activity is HoldScrollActivity ||
      activity is DragScrollActivity ||
      userScrollDirection != ScrollDirection.idle;

  Future<void> runSelectionAnimation(Future<void> Function() scroll) async {
    final previous = activity;
    final completion = scroll();
    final started = activity;
    // ensureVisible may leave the inner position untouched when already aligned.
    if (started == previous || started is! DrivenScrollActivity) {
      await completion;
      return;
    }
    _selectionActivity = started;
    try {
      await completion;
    } finally {
      if (identical(_selectionActivity, started)) {
        _selectionActivity = null;
      }
    }
  }

  void cancelSelectionAnimation() {
    // A drag, hold or other activity can replace the animation before its
    // Future completes. Cancel only if this exact animation still owns the position.
    if (_selectionActivity != null && identical(activity, _selectionActivity)) {
      jumpTo(pixels);
    }
  }
}
