import 'package:material_ui/material_ui.dart';

import 't_check_box.dart';
import 't_selection_card.dart';

@immutable
/// 复选框组的数据项。
class TCheckboxOption<T> {
  const TCheckboxOption({
    required this.value,
    required this.label,
    this.subTitle,
    this.disabled = false,
  });

  /// 选项值。
  final T value;

  /// 主文案。
  final String label;

  /// 副文案。
  final String? subTitle;

  /// 是否禁用该项。
  final bool disabled;
}

/// 自定义复选框组数据项构建器。
/// [context] 复选框组选项的构建上下文。
/// [option] 当前数据项。
/// [selected] 当前数据项是否选中。
/// [disabled] 当前数据项是否禁用。
///
/// ## 返回值
/// 当前数据项的自定义内容。
typedef TCheckboxOptionBuilder<T> =
    Widget Function(
      BuildContext context,
      TCheckboxOption<T> option,
      bool selected,
      bool disabled,
    );

/// 数据驱动且严格受控的复选框组。
class TCheckboxGroup<T> extends StatelessWidget {
  const TCheckboxGroup({
    super.key,
    required this.value,
    required this.options,
    this.onChanged,
    this.direction = Axis.vertical,
    this.columns = 1,
    this.cardMode = false,
    this.showDivider = true,
    this.contentDirection = TContentDirection.right,
    this.size = TCheckboxSize.medium,
    this.maxSelected,
    @Deprecated(
      'Use onSelectionLimitExceeded instead. Deprecated in 1.1.0; remove in 2.0.0.',
    )
    VoidCallback? onMaxSelected,
    VoidCallback? onSelectionLimitExceeded,
    this.itemBuilder,
  }) : _onSelectionLimitExceeded = onSelectionLimitExceeded,
       _onMaxSelected = onSelectionLimitExceeded ?? onMaxSelected,
       assert(columns > 0);

  /// 受控选中项列表。
  final List<T> value;

  /// 复选框数据项。
  final List<TCheckboxOption<T>> options;

  /// 选中项列表变更回调；为 null 时整组禁用。
  /// 回调提供完整选中列表，按 options 的顺序排列；父组件需回传新的 value。
  final ValueChanged<List<T>>? onChanged;

  /// 排列方向。
  final Axis direction;

  /// 每行列数，必须大于 0。
  final int columns;

  /// 是否使用卡片模式。
  final bool cardMode;

  /// 普通模式是否显示项间分割线，默认显示；卡片模式不显示。
  final bool showDivider;

  /// 控件与文案排列方向。
  final TContentDirection contentDirection;

  /// 复选框尺寸。
  final TCheckboxSize size;

  /// 最多可选数量。
  /// null 时不限制；达到上限后阻止新增选择，但仍允许取消。设为 0 时不能新增选择。
  final int? maxSelected;

  /// 新增选择被数量上限阻止时触发；达到上限本身不触发。
  /// 与旧参数同时提供时优先使用本参数。
  // ignore: deprecated_member_use_from_same_package
  VoidCallback? get onSelectionLimitExceeded =>
      // ignore: deprecated_member_use_from_same_package
      _onSelectionLimitExceeded ?? onMaxSelected;

  final VoidCallback? _onSelectionLimitExceeded;
  final VoidCallback? _onMaxSelected;

  /// 已废弃，此为兼容入口。请使用 [onSelectionLimitExceeded]；将在 2.0.0 删除。
  @Deprecated(
    'Use onSelectionLimitExceeded instead. Deprecated in 1.1.0; remove in 2.0.0.',
  )
  VoidCallback? get onMaxSelected => _onMaxSelected;

  /// 自定义数据项视觉；交互仍由组接管。
  final TCheckboxOptionBuilder<T>? itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (cardMode) {
      final cardDirection = direction;
      final cardColumns = columns;
      // 先执行自定义构建器，再读取副标题状态，保持原有求值顺序。
      final cardChildren = List<Widget>.generate(options.length, (index) {
        return _buildItem(context, options[index], index);
      });
      return TSelectionCardGroupLayout(
        direction: cardDirection,
        columns: cardColumns,
        itemHasSubtitles: [
          for (final option in options) option.subTitle?.isNotEmpty == true,
        ],
        children: cardChildren,
      );
    }
    if (direction == Axis.vertical && columns == 1) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(options.length, (index) {
          return _buildItem(context, options[index], index);
        }),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth / columns
            : null;
        return Wrap(
          children: List.generate(options.length, (index) {
            final child = _buildItem(context, options[index], index);
            return width == null ? child : SizedBox(width: width, child: child);
          }),
        );
      },
    );
  }

  Widget _buildItem(
    BuildContext context,
    TCheckboxOption<T> option,
    int index,
  ) {
    final selected = value.contains(option.value);
    final disabled = onChanged == null || option.disabled;
    if (itemBuilder != null) {
      final child = itemBuilder!(context, option, selected, disabled);
      return Semantics(
        enabled: !disabled,
        checked: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: disabled ? null : () => _toggle(option, selected),
          child: child,
        ),
      );
    }
    return TCheckbox(
      value: selected,
      onChanged: disabled ? null : (_) => _toggle(option, selected),
      title: option.label,
      subTitle: option.subTitle,
      cardMode: cardMode,
      showDivider: showDivider && index < options.length - 1,
      contentDirection: contentDirection,
      size: size,
    );
  }

  void _toggle(TCheckboxOption<T> option, bool selected) {
    final next = value.toSet();
    if (selected) {
      next.remove(option.value);
    } else {
      if (maxSelected != null && next.length >= maxSelected!) {
        onSelectionLimitExceeded?.call();
        return;
      }
      next.add(option.value);
    }
    onChanged?.call([
      for (final item in options)
        if (next.contains(item.value)) item.value,
    ]);
  }
}
