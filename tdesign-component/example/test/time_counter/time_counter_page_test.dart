import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import 'package:tdesign_flutter_example/base/example_widget.dart';

import '../demo_page_test_utils.dart';
import 'time_counter_demo_test_spec.dart';

void main() {
  registerDemoStructureTests(timeCounterDemoPageTestSpec);

  testWidgets('公开 Demo 使用十一条目标场景和准确配置', (tester) async {
    await pumpFullDemoPage(
      tester,
      timeCounterDemoPageTestSpec,
      ThemeMode.light,
    );

    final counters = tester
        .widgetList<TTimeCounter>(find.byType(TTimeCounter))
        .toList();
    expect(counters, hasLength(21));
    expect(counters.every((counter) => counter.time == 96 * 60 * 1000), isTrue);
    expect(counters[1].format, 'HH:mm:ss:SSS');
    expect(counters[4].variant, TTimeCounterVariant.round);
    expect(counters[4].splitWithUnit, isTrue);
    expect(counters[5].variant, TTimeCounterVariant.highlight);
    expect(counters[5].splitWithUnit, isTrue);
    expect(counters[5].content, isNull);
    expect(
      tester.widget<ExamplePage>(find.byType(ExamplePage)).showTestModule,
      isTrue,
    );
    expect(find.text('用于实时展示计时数值，支持正向计时与倒计时。'), findsOneWidget);

    for (final counter in counters) {
      expect(tester.getTopLeft(find.byWidget(counter)).dx, 16);
    }

    for (var group = 0; group < 5; group++) {
      final offset = 6 + group * 3;
      expect(counters[offset].size, TTimeCounterSize.small);
      expect(counters[offset + 1].size, isNull);
      expect(counters[offset + 2].size, TTimeCounterSize.large);
    }
    expect(
      counters
          .sublist(12, 18)
          .every(
            (counter) =>
                counter.variant == TTimeCounterVariant.square ||
                counter.variant == TTimeCounterVariant.round,
          ),
      isTrue,
    );
    expect(
      counters
          .sublist(18)
          .every(
            (counter) =>
                counter.variant == TTimeCounterVariant.round &&
                counter.splitWithUnit == true,
          ),
      isTrue,
    );
  });

  testWidgets('公开倒计时真实跨秒更新且无底色单位由标准形态渲染', (tester) async {
    await pumpFullDemoPage(
      tester,
      timeCounterDemoPageTestSpec,
      ThemeMode.light,
    );
    final first = find.byType(TTimeCounter).first;
    expect(
      find.descendant(of: first, matching: find.text('36')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: first, matching: find.text('00')),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 1));
    expect(
      find.descendant(of: first, matching: find.text('35')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: first, matching: find.text('59')),
      findsOneWidget,
    );

    final custom = find.byType(TTimeCounter).at(5);
    expect(
      find.descendant(of: custom, matching: find.text('时')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: custom, matching: find.text('分')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: custom, matching: find.text('秒')),
      findsOneWidget,
    );
  });

  testWidgets('十一条查看代码资产均来自当前实现且依赖完整', (tester) async {
    const files = [
      'timeCounter.TimeCounterSimpleExample.txt',
      'timeCounter.TimeCounterMillisecondSimpleExample.txt',
      'timeCounter.TimeCounterSquareSimpleExample.txt',
      'timeCounter.TimeCounterRoundSimpleExample.txt',
      'timeCounter.TimeCounterUnitSimpleExample.txt',
      'timeCounter.TimeCounterCustomUnitSimpleExample.txt',
      'timeCounter.TimeCounterDefaultSizesExample.txt',
      'timeCounter.TimeCounterMillisecondSizesExample.txt',
      'timeCounter.TimeCounterSquareSizesExample.txt',
      'timeCounter.TimeCounterRoundSizesExample.txt',
      'timeCounter.TimeCounterUnitSizesExample.txt',
    ];
    for (final file in files) {
      final source = await rootBundle.loadString('assets/code/$file');
      expect(source, contains('TTimeCounter'));
      expect(source, contains('96 * 60 * 1000'));
      expect(source, isNot(contains('_demoTime')));
      expect(source, isNot(contains('_sizeColumn')));
    }
  });
}
