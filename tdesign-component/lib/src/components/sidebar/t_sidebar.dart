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
  final _scrollerController = ScrollController();
  final Map<int, GlobalKey> _itemKeys = {};

  /// 程序化滚动任务序号。只有最后一次请求可以继续驱动滚动；
  /// 列表被替换或已有更新的请求时，旧任务必须退出，
  /// 不能再用过期的 index 估算位置去覆盖最新选中项。
  int _scrollTask = 0;

  /// 是否有程序化滚动（`animateTo` / `ensureVisible`）正在进行。
  bool _isProgrammaticScroll = false;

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
    final task = ++_scrollTask;
    // 中断仍在进行的上一次程序化滚动：它的目标基于旧列表，继续运行会在列表
    // 缩短后被 clamp 到新的 maxScrollExtent，已定位好的视口会再次被拖回列表末端。
    if (_isProgrammaticScroll && _scrollerController.hasClients) {
      _scrollerController.jumpTo(_scrollerController.position.pixels);
    }
    _isProgrammaticScroll = true;
    try {
      await _runScrollToItem(item, task);
    } finally {
      // 只有最后一次请求负责结束程序化滚动态
      if (task == _scrollTask) {
        _isProgrammaticScroll = false;
      }
    }
  }

  Future<void> _runScrollToItem(_SideBarItemData item, int task) async {
    final itemContext = item.key.currentContext;
    if (itemContext != null) {
      await _ensureItemVisible(itemContext);
      return;
    }
    if (!_scrollerController.hasClients) {
      return;
    }

    // 延迟列表先按实际已布局项目的高度接近目标，避免字体增长后
    // 固定 56dp 估算停在错误位置；每次布局后再校正。
    for (var attempt = 0; attempt < displayChildren.length; attempt++) {
      if (!mounted || !_scrollerController.hasClients || task != _scrollTask) {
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
      final position = _scrollerController.position;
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
      await _scrollerController.animateTo(
        target,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _ensureItemVisible(BuildContext context) {
    return Scrollable.ensureVisible(
      context,
      alignment: 0.5,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeInOut,
    );
  }

  @override
  void initState() {
    super.initState();
    getDisplayChildren();
    _syncSelectedValue(widget.value);
  }

  void getDisplayChildren() {
    // 列表可能被缩短或重排，进行中的滚动任务基于旧 index 估算，必须作废。
    _scrollTask++;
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
