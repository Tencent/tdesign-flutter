import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import 'package:tdesign_flutter_example/base/example_widget.dart';
import 'package:tdesign_flutter_example/page/progress/progress_button_example.dart';

import '../demo_page_test_utils.dart';
import 'progress_demo_test_spec.dart';

void main() {
  registerDemoStructureTests(progressDemoPageTestSpec);

  testWidgets('公开 Demo 展示完整形态与状态矩阵', (tester) async {
    await pumpFullDemoPage(tester, progressDemoPageTestSpec, ThemeMode.light);

    final progress = tester.widgetList<TProgress>(find.byType(TProgress));
    expect(progress, hasLength(20));
    expect(
      progress.where((item) => item.variant == TProgressVariant.linear),
      hasLength(6),
    );
    expect(
      progress.where((item) => item.variant == TProgressVariant.plump),
      hasLength(6),
    );
    expect(
      progress.where((item) => item.variant == TProgressVariant.circular),
      hasLength(5),
    );
    expect(
      progress.where((item) => item.variant == TProgressVariant.microCircular),
      hasLength(1),
    );
    expect(
      progress.where((item) => item.variant == TProgressVariant.button),
      hasLength(1),
    );
    expect(
      progress.where((item) => item.variant == TProgressVariant.microButton),
      hasLength(1),
    );
    expect(progress.where((item) => item.gradient != null), hasLength(2));
    expect(
      progress
          .where((item) => item.status == TProgressStatus.success)
          .map((item) => item.value),
      contains(1),
    );
    for (final status in TProgressStatus.values) {
      expect(
        progress.where((item) => item.status == status),
        isNotEmpty,
        reason: status.name,
      );
    }

    final page = tester.widget<ExamplePage>(find.byType(ExamplePage));
    expect(page.showTestModule, isTrue);
    expect(page.backgroundColor, isNull);
    expect(page.itemMargin, isNull);

    final itemDescription = find.text('线性进度条').first;
    expect(tester.getTopLeft(itemDescription).dx, 16);

    final baseLinear = progress.firstWhere(
      (item) => item.variant == TProgressVariant.linear,
    );
    expect(baseLinear.value, 0.8);
    final baseLinearFinder = find.byWidget(baseLinear);
    expect(
      tester
          .getSize(
            find.descendant(
              of: baseLinearFinder,
              matching: find.byKey(const ValueKey('progress-track')),
            ),
          )
          .height,
      6,
    );
    final labelFinder = find.descendant(
      of: baseLinearFinder,
      matching: find.text('80%'),
    );
    expect(labelFinder, findsOneWidget);
    expect(
      tester
          .getTopRight(
            find.descendant(
              of: baseLinearFinder,
              matching: find.byKey(const ValueKey('progress-track')),
            ),
          )
          .dx,
      lessThan(tester.getTopLeft(labelFinder).dx),
    );

    final circular = progress
        .where((item) => item.variant == TProgressVariant.circular)
        .toList();
    final statusCircular = circular.skip(1).toList();
    final statusOffsets = statusCircular
        .map((item) => tester.getTopLeft(find.byWidget(item)))
        .toList();
    expect(statusOffsets.map((offset) => offset.dx).toSet(), hasLength(1));
    expect(
      statusOffsets.map((offset) => offset.dy),
      orderedEquals(statusOffsets.map((offset) => offset.dy).toList()..sort()),
    );
  });

  testWidgets('单个按钮进度点击后按 1% 自动推进到 80%', (tester) async {
    await pumpFullDemoPage(tester, progressDemoPageTestSpec, ThemeMode.light);

    final button = find.byKey(const Key('progress-button'));
    expect(
      find.descendant(of: button, matching: find.text('开始')),
      findsOneWidget,
    );
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pump();
    expect(
      find.descendant(of: button, matching: find.text('1%')),
      findsOneWidget,
    );
    for (var percent = 2; percent <= 80; percent++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
    expect(
      find.descendant(of: button, matching: find.text('80%')),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('按钮进度在父级重建时保持状态且忽略重复点击', (tester) async {
    late StateSetter rebuildParent;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              child: StatefulBuilder(
                builder: (context, setState) {
                  rebuildParent = setState;
                  return const ProgressButtonExample();
                },
              ),
            ),
          ),
        ),
      ),
    );

    final button = find.byKey(const Key('progress-button'));
    await tester.tap(button);
    await tester.pump(const Duration(milliseconds: 270));
    expect(
      find.descendant(of: button, matching: find.text('10%')),
      findsOneWidget,
    );

    rebuildParent(() {});
    await tester.pump();
    expect(
      find.descendant(of: button, matching: find.text('10%')),
      findsOneWidget,
    );

    await tester.tap(button);
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.descendant(of: button, matching: find.text('20%')),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.descendant(of: button, matching: find.text('80%')),
      findsOneWidget,
    );
  });

  testWidgets('微型按钮点击后切换播放状态并推进圆环', (tester) async {
    await pumpFullDemoPage(tester, progressDemoPageTestSpec, ThemeMode.light);

    final button = find.byKey(const Key('progress-micro-button'));
    expect(
      find.descendant(of: button, matching: find.byIcon(TIcons.play)),
      findsOneWidget,
    );
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.descendant(of: button, matching: find.byIcon(TIcons.pause)),
      findsOneWidget,
    );
  });
}
