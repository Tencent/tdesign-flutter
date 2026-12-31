import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
import 'package:tdesign_flutter_example/base/intl_resource_delegate.dart';
import 'package:tdesign_flutter_example/l10n/app_localizations.dart';
import 'package:tdesign_flutter_example/page/calendar/calendar_described_example.dart';
import 'package:tdesign_flutter_example/page/calendar/calendar_double_described_example.dart';
import 'package:tdesign_flutter_example/page/calendar/calendar_limited_example.dart';
import 'package:tdesign_flutter_example/page/calendar/calendar_localized_example.dart';
import 'package:tdesign_flutter_example/page/calendar/calendar_multiple_example.dart';
import 'package:tdesign_flutter_example/page/calendar/calendar_page.dart';
import 'package:tdesign_flutter_example/page/calendar/calendar_range_example.dart';
import 'package:tdesign_flutter_example/page/calendar/calendar_single_example.dart';
import 'package:tdesign_flutter_example/page/calendar/calendar_switch_mode_example.dart';

import '../demo_page_test_utils.dart';

const calendarPopupDemoCases = <(String, Widget, String)>[
  ('single', CalendarSingleExample(), 'calendar-single-trigger'),
  ('multiple', CalendarMultipleExample(), 'calendar-multiple-trigger'),
  (
    'single-description',
    CalendarDescribedExample(),
    'calendar-single-description-trigger',
  ),
  (
    'double-description',
    CalendarDoubleDescribedExample(),
    'calendar-double-description-trigger',
  ),
  ('switch', CalendarSwitchModeExample(), 'calendar-switch-trigger'),
  ('range', CalendarRangeExample(), 'calendar-range-trigger'),
  ('localized', CalendarLocalizedExample(), 'calendar-localized-trigger'),
  ('limited', CalendarLimitedExample(), 'calendar-limited-trigger'),
];

final calendarDemoPageTestSpec = DemoPageTestSpec(
  name: 'calendar',
  title: 'Calendar 日历',
  page: TCalendarPage(referenceDate: DateTime(2023, 3, 10)),
  expectedTexts: [
    '按照日历形式展示数据或日期的容器。',
    '01 组件类型',
    '基础日历',
    '单个选择日历',
    '多个选择日历',
    '带单行描述的日历',
    '带双行描述的日历',
    '带翻页功能的日历',
    '可选择区间日期的日历',
    '2022-02-19',
    '2022-02-21',
    '02 组件样式',
    '国际化',
    '含不可选的日历',
    '不使用 Popup',
    '日历标题',
  ],
  componentType: TCalendar,
  expectedComponentCount: 1,
  useAlignmentCjkFont: true,
  supplementalCjkFontFamily: 'TDesign Calendar Golden CJK',
  supplementalCjkFontPath: 'test/fonts/CalendarGoldenCJK-Regular.otf',
);

/// 与 Example App 一样按当前 BuildContext 解析资源，不能用默认中文代理验证国际化。
void configureCalendarDemoResources() {
  setUp(
    () => setTResourceBuilder(
      (context) => AppLocalizations.of(context) == null
          ? null
          : IntlResourceDelegate(context),
      needAlwaysBuild: true,
    ),
  );
  tearDown(() => setTResourceBuilder((_) => null, needAlwaysBuild: true));
}
