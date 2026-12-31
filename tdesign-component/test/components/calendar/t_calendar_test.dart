import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/src/components/calendar/t_calendar_cell.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

Widget _buildTestApp(Widget child) {
  return Theme(
    data: ThemeData(extensions: [TThemeData.defaultData()]),
    child: MaterialApp(home: Scaffold(body: child)),
  );
}

/// 把 [DateTime] 归一化到当天 00:00（与 TCalendar 内部 `_getValue` 行为一致），
/// 便于在断言中比较。测试 fixture 都使用 `DateTime(y, m, d)` 字面量构造，
/// 因此默认即为归一化值。
DateTime _day(int y, int m, int d) => DateTime(y, m, d);

void main() {
  group('TCalendar 日期选择', () {
    final firstDate = _day(2024, 6, 1);
    final firstChoice = _day(2024, 6, 15);
    final secondChoice = _day(2024, 6, 20);
    final earlierChoice = _day(2024, 6, 10);
    final changes = <List<DateTime>>[];

    setUp(changes.clear);

    Finder cell(DateTime date) => find.byWidgetPredicate(
      (widget) => widget is TCalendarCell && widget.cell?.date == date,
      description: 'Calendar cell for ${date.toIso8601String()}',
    );

    Future<void> tapDate(WidgetTester tester, DateTime date) async {
      final target = cell(date).hitTestable();
      expect(target, findsOneWidget);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> mountCalendar(
      WidgetTester tester, {
      TCalendarVariant variant = TCalendarVariant.single,
      List<DateTime> initialValue = const [],
      DateTime? minDate,
      bool enabled = true,
    }) async {
      var value = initialValue;
      await tester.pumpWidget(
        _buildTestApp(
          StatefulBuilder(
            builder: (context, setState) => TCalendar(
              variant: variant,
              value: value,
              minDate: minDate ?? firstDate,
              maxDate: _day(2024, 6, 30),
              onChanged: enabled
                  ? (next) {
                      changes.add(next);
                      setState(() => value = next);
                    }
                  : null,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('单选只在选中值变化时发出完整日期', (tester) async {
      await mountCalendar(tester, initialValue: [firstChoice]);

      await tapDate(tester, firstChoice);
      expect(changes, isEmpty);

      await tapDate(tester, secondChoice);
      expect(changes, [
        [secondChoice],
      ]);
    });

    testWidgets('超出可选范围的日期不会发出选中值', (tester) async {
      final disabledDate = _day(2024, 6, 5);
      await mountCalendar(
        tester,
        initialValue: [firstChoice],
        minDate: earlierChoice,
      );

      expect(
        tester.widget<TCalendarCell>(cell(disabledDate)).cell?.selectType,
        DateSelectType.disabled,
      );
      await tapDate(tester, disabledDate);
      expect(changes, isEmpty);
    });

    testWidgets('未传 onChanged 时保持原选中值', (tester) async {
      await mountCalendar(tester, initialValue: [firstChoice], enabled: false);

      final target = cell(secondChoice);
      expect(target, findsOneWidget);
      expect(target.hitTestable(), findsNothing);
      await tester.tapAt(tester.getCenter(target));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TCalendarCell>(cell(firstChoice)).cell?.selectType,
        DateSelectType.selected,
      );
      expect(
        tester.widget<TCalendarCell>(cell(secondChoice)).cell?.selectType,
        DateSelectType.empty,
      );
    });

    testWidgets('多选可累加和取消，直到选中列表为空', (tester) async {
      await mountCalendar(
        tester,
        variant: TCalendarVariant.multiple,
        initialValue: [firstChoice],
      );

      await tapDate(tester, secondChoice);
      await tapDate(tester, secondChoice);
      await tapDate(tester, firstChoice);
      expect(changes, [
        [firstChoice, secondChoice],
        [firstChoice],
        <DateTime>[],
      ]);
    });

    testWidgets('区间选择支持完成区间、重选和提前起点', (tester) async {
      await mountCalendar(tester, variant: TCalendarVariant.range);

      await tapDate(tester, firstChoice);
      await tapDate(tester, secondChoice);
      await tapDate(tester, firstChoice);
      await tapDate(tester, earlierChoice);
      expect(changes, [
        [firstChoice],
        [firstChoice, secondChoice],
        [firstChoice],
        [earlierChoice],
      ]);
    });
  });

  group('TCalendar — value 与 anchorDate', () {
    testWidgets('运行期变更 value 会同步受控选中态', (tester) async {
      final day15 = _day(2024, 6, 15);
      final day10 = _day(2024, 6, 10);
      final minDate = _day(2024, 6, 1);
      final maxDate = _day(2024, 6, 30);
      var onChangeCount = 0;

      await tester.pumpWidget(
        _buildTestApp(
          TCalendar(
            variant: TCalendarVariant.single,
            value: [day15],
            minDate: minDate,
            maxDate: maxDate,
            onChanged: (_) => onChangeCount++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 父级改 value 为 10，受控高亮同步更新。
      await tester.pumpWidget(
        _buildTestApp(
          TCalendar(
            variant: TCalendarVariant.single,
            value: [day10],
            minDate: minDate,
            maxDate: maxDate,
            onChanged: (_) => onChangeCount++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('10'));
      await tester.pump();
      expect(onChangeCount, 0);

      await tester.tap(find.text('15'));
      await tester.pump();
      expect(onChangeCount, 1);
      expect(find.text('20'), findsWidgets);
    });

    testWidgets('更换 Key 后仍使用当前受控 value', (tester) async {
      final day15 = _day(2024, 6, 15);
      final day10 = _day(2024, 6, 10);
      final minDate = _day(2024, 6, 1);
      final maxDate = _day(2024, 6, 30);
      var onChangeCount = 0;

      await tester.pumpWidget(
        _buildTestApp(
          TCalendar(
            key: const Key('cal-a'),
            variant: TCalendarVariant.single,
            value: [day15],
            minDate: minDate,
            maxDate: maxDate,
            onChanged: (_) => onChangeCount++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _buildTestApp(
          TCalendar(
            key: const Key('cal-b'),
            variant: TCalendarVariant.single,
            value: [day10],
            minDate: minDate,
            maxDate: maxDate,
            onChanged: (_) => onChangeCount++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('10'));
      await tester.pump();
      expect(onChangeCount, 0);
    });

    testWidgets('空 value 时首屏定位到 anchorDate', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          TCalendar(
            variant: TCalendarVariant.single,
            value: const [],
            anchorDate: _day(2026, 1, 1),
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 默认 minDate 为 1970-01；若 anchor 未下发 body，首屏会停在 1970 年。
      expect(find.textContaining('1970'), findsNothing);
      expect(find.textContaining('2026'), findsWidgets);
    });

    testWidgets('运行期更新 anchorDate 可重新滚动到目标月', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          TCalendar(
            value: const [],
            anchorDate: _day(2024, 1, 1),
            minDate: _day(2024, 1, 1),
            maxDate: _day(2024, 12, 31),
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        _buildTestApp(
          TCalendar(
            value: const [],
            anchorDate: _day(2024, 6, 1),
            minDate: _day(2024, 1, 1),
            maxDate: _day(2024, 12, 31),
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('6'), findsWidgets);
    });
  });

  // -----------------------------------------------------------------------
  // 边界条件
  // -----------------------------------------------------------------------
  group('TCalendar — 边界条件', () {
    testWidgets('空 value 时正常渲染', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          TCalendar(
            variant: TCalendarVariant.single,
            value: const [],
            minDate: _day(2024, 6, 1),
            maxDate: _day(2024, 6, 30),
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 应能看到日期
      expect(find.text('1'), findsWidgets);
      expect(find.text('15'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
    });

    testWidgets('可选范围仅相邻两天时正常渲染', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          TCalendar(
            variant: TCalendarVariant.single,
            value: const [],
            minDate: _day(2024, 6, 1),
            maxDate: _day(2024, 6, 2),
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1'), findsWidgets);
      expect(find.text('2'), findsWidgets);
    });

    testWidgets('运行期收窄 maxDate 后超出范围日期不可选', (tester) async {
      List<DateTime>? result;

      await tester.pumpWidget(
        _buildTestApp(_RuntimeMaxDateHarness(onChanged: (v) => result = v)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('15'));
      await tester.pump();
      expect(result, isNotNull);
      expect(result!.single, _day(2024, 6, 15));

      await tester.tap(find.text('收窄范围'));
      await tester.pumpAndSettle();

      result = null;
      await tester.tap(find.text('25'));
      await tester.pump();
      expect(result, isNull);
    });

    testWidgets('运行期变更 firstDayOfWeek 后仍可正常点选', (tester) async {
      List<DateTime>? result;

      await tester.pumpWidget(
        _buildTestApp(_RuntimeWeekStartHarness(onChanged: (v) => result = v)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('切到周一'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('15'));
      await tester.pump();
      expect(result, isNotNull);
      expect(result!.single, _day(2024, 6, 15));
    });

    testWidgets('运行期变更 style.cellHeight 后格高更新', (tester) async {
      await tester.pumpWidget(_buildTestApp(const _RuntimeStyleHarness()));
      await tester.pumpAndSettle();

      final cellGesture = find
          .descendant(
            of: find.byType(TCalendar),
            matching: find.byType(GestureDetector),
          )
          .first;
      final heightBefore = tester.getSize(cellGesture).height;

      await tester.tap(find.text('加高'));
      await tester.pumpAndSettle();

      final heightAfter = tester.getSize(cellGesture).height;
      expect(heightAfter, greaterThan(heightBefore));
    });

    testWidgets('firstDayOfWeek = monday（周一开始）正常渲染', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          TCalendar(
            variant: TCalendarVariant.single,
            value: const [],
            firstDayOfWeek: TCalendarFirstDayOfWeek.monday,
            minDate: _day(2024, 6, 1),
            maxDate: _day(2024, 6, 30),
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('15'), findsOneWidget);
    });
  });
}

/// 运行期收窄 [TCalendar.maxDate] 的测试夹具。
class _RuntimeMaxDateHarness extends StatefulWidget {
  const _RuntimeMaxDateHarness({required this.onChanged});

  final ValueChanged<List<DateTime>> onChanged;

  @override
  State<_RuntimeMaxDateHarness> createState() => _RuntimeMaxDateHarnessState();
}

class _RuntimeMaxDateHarnessState extends State<_RuntimeMaxDateHarness> {
  DateTime _maxDate = _day(2024, 6, 30);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextButton(
          onPressed: () => setState(() => _maxDate = _day(2024, 6, 20)),
          child: const Text('收窄范围'),
        ),
        Expanded(
          child: TCalendar(
            variant: TCalendarVariant.single,
            value: const [],
            minDate: _day(2024, 6, 1),
            maxDate: _maxDate,
            onChanged: widget.onChanged,
          ),
        ),
      ],
    );
  }
}

/// 运行期切换 [TCalendar.firstDayOfWeek] 的测试夹具。
class _RuntimeWeekStartHarness extends StatefulWidget {
  const _RuntimeWeekStartHarness({required this.onChanged});

  final ValueChanged<List<DateTime>> onChanged;

  @override
  State<_RuntimeWeekStartHarness> createState() =>
      _RuntimeWeekStartHarnessState();
}

class _RuntimeWeekStartHarnessState extends State<_RuntimeWeekStartHarness> {
  TCalendarFirstDayOfWeek _firstDayOfWeek = TCalendarFirstDayOfWeek.sunday;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextButton(
          onPressed: () =>
              setState(() => _firstDayOfWeek = TCalendarFirstDayOfWeek.monday),
          child: const Text('切到周一'),
        ),
        Expanded(
          child: TCalendar(
            variant: TCalendarVariant.single,
            value: const [],
            firstDayOfWeek: _firstDayOfWeek,
            minDate: _day(2024, 6, 1),
            maxDate: _day(2024, 6, 30),
            onChanged: widget.onChanged,
          ),
        ),
      ],
    );
  }
}

/// 运行期变更 TCalendar.style 的测试夹具。
class _RuntimeStyleHarness extends StatefulWidget {
  const _RuntimeStyleHarness();

  @override
  State<_RuntimeStyleHarness> createState() => _RuntimeStyleHarnessState();
}

class _RuntimeStyleHarnessState extends State<_RuntimeStyleHarness> {
  double _cellHeight = 60;

  /// 与 [TCalendar] 内联默认高度公式一致，避免格高变大后 body 溢出。
  double _calendarHeightFor(double cellHeight) {
    const weekdayHeight = 46.0;
    const monthTitleHeight = 22.0;
    const bodyPadding = 16.0;
    const verticalGap = 8.0;
    const visibleRows = 5;
    return weekdayHeight +
        monthTitleHeight +
        visibleRows * (cellHeight + verticalGap) +
        bodyPadding * 2;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextButton(
          onPressed: () => setState(() => _cellHeight = 80),
          child: const Text('加高'),
        ),
        SizedBox(
          height: _calendarHeightFor(_cellHeight),
          child: Theme(
            data: Theme.of(
              context,
            ).mergeExtension(TCalendarThemeData(cellHeight: _cellHeight)),
            child: TCalendar(
              variant: TCalendarVariant.single,
              value: const [],
              minDate: _day(2024, 6, 1),
              maxDate: _day(2024, 6, 30),
              onChanged: (_) {},
            ),
          ),
        ),
      ],
    );
  }
}
