class ComponentTestManifest {
  const ComponentTestManifest({
    required this.name,
    required this.coverageTargets,
    required this.componentTests,
    this.exampleTests = const [],
    required this.visualTests,
  });

  final String name;
  final List<String> coverageTargets;
  final List<String> componentTests;
  final List<String> exampleTests;
  final List<VisualTestManifest> visualTests;
}

class VisualTestManifest {
  const VisualTestManifest({
    required this.name,
    required this.workingDirectory,
    required this.testFiles,
    this.kind = VisualTestKind.demo,
    this.arguments = const [],
  });

  final String name;
  final String workingDirectory;
  final List<String> testFiles;
  final VisualTestKind kind;
  final List<String> arguments;
}

enum VisualTestKind {
  /// 公开 Example 页面及其真实交互状态。
  demo,

  /// 脱离 Example 页面、直接固定组件渲染契约的聚焦场景。
  component,
}

const sharedExampleTests = [
  'test/widget_test.dart',
  'test/documentation_examples_test.dart',
  'test/demo_build_info_test.dart',
  'test/example_code_viewer_test.dart',
  'test/api_docs_test.dart',
  'test/web_theme_message_test.dart',
  'test/tool/generator_theme_test.dart',
  'test/theme/all_component_web_theme_test.dart',
  'test/web_theme_listener_lifecycle_test.dart',
  'test/demo_page_test_utils_test.dart',
];

// Share the Theme Demo process without adding a separate Flutter startup.
const demoInfrastructureGoldens = [
  'test/infrastructure/code_viewer/example_code_viewer_golden_test.dart',
  'test/infrastructure/guides/documentation_golden_test.dart',
];

const componentTestManifests = <ComponentTestManifest>[
  ComponentTestManifest(
    name: 'avatar',
    coverageTargets: ['lib/src/components/avatar/'],
    componentTests: [
      'test/components/avatar/t_avatar_test.dart',
      'test/components/avatar/t_avatar_label_layout_test.dart',
    ],
    exampleTests: ['test/avatar/avatar_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Avatar Demo',
        workingDirectory: 'example',
        testFiles: ['test/avatar/avatar_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'action_sheet',
    coverageTargets: ['lib/src/components/action_sheet/'],
    componentTests: [
      'test/components/action_sheet/t_action_sheet_grid_test.dart',
      'test/components/action_sheet/t_action_sheet_item_widget_test.dart',
      'test/components/action_sheet/t_action_sheet_list_test.dart',
      'test/components/action_sheet/t_action_sheet_test.dart',
    ],
    exampleTests: ['test/action_sheet/action_sheet_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'ActionSheet safe area',
        workingDirectory: '.',
        testFiles: [
          'test/components/action_sheet/t_action_sheet_safe_area_golden_test.dart',
        ],
        kind: VisualTestKind.component,
      ),
      VisualTestManifest(
        name: 'ActionSheet Demo',
        workingDirectory: 'example',
        testFiles: ['test/action_sheet/action_sheet_page_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'badge',
    coverageTargets: ['lib/src/components/badge/'],
    componentTests: ['test/components/badge/t_badge_test.dart'],
    exampleTests: ['test/badge/badge_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Badge Component',
        workingDirectory: '.',
        testFiles: ['test/components/badge/t_badge_golden_test.dart'],
        kind: VisualTestKind.component,
      ),
      VisualTestManifest(
        name: 'Badge Demo',
        workingDirectory: 'example',
        testFiles: ['test/badge/badge_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'cell',
    coverageTargets: ['lib/src/components/cell/'],
    componentTests: ['test/components/cell/t_cell_test.dart'],
    exampleTests: ['test/cell/cell_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Cell Component',
        workingDirectory: '.',
        testFiles: ['test/components/cell/t_cell_golden_test.dart'],
        kind: VisualTestKind.component,
      ),
      VisualTestManifest(
        name: 'Cell Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/cell/cell_page_test.dart',
          'test/cell/cell_demo_golden_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'backtop',
    coverageTargets: ['lib/src/components/backtop/'],
    componentTests: [
      'test/components/backtop/t_backtop_test.dart',
      'test/components/backtop/t_backtop_theme_test.dart',
      'test/components/backtop/t_backtop_widget_test.dart',
    ],
    exampleTests: ['test/backtop/backtop_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'BackTop Component',
        workingDirectory: '.',
        testFiles: ['test/components/backtop/t_backtop_golden_test.dart'],
        kind: VisualTestKind.component,
      ),
      VisualTestManifest(
        name: 'BackTop Demo',
        workingDirectory: 'example',
        testFiles: ['test/backtop/backtop_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'button',
    coverageTargets: ['lib/src/components/button/'],
    componentTests: [
      'test/components/button/t_button_label_layout_test.dart',
      'test/components/text/t_text_label_frame_test.dart',
      'test/components/button/t_button_test.dart',
      'test/components/button/t_button_text_layout_test.dart',
      'test/components/button/t_button_theme_priority_test.dart',
      'test/components/button/t_button_theme_test.dart',
      'test/components/button/t_button_widget_test.dart',
    ],
    visualTests: [
      VisualTestManifest(
        name: 'Button Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/button/button_demo_test.dart',
          'test/button/button_layout_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'cascader',
    coverageTargets: ['lib/src/components/cascader/'],
    componentTests: ['test/components/cascader/t_cascader_test.dart'],
    exampleTests: ['test/cascader/cascader_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Cascader Component',
        workingDirectory: '.',
        testFiles: ['test/components/cascader/t_cascader_golden_test.dart'],
        kind: VisualTestKind.component,
      ),
      VisualTestManifest(
        name: 'Cascader Demo',
        workingDirectory: 'example',
        testFiles: ['test/cascader/cascader_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'picker',
    coverageTargets: ['lib/src/components/picker/'],
    componentTests: [
      'test/components/picker/t_picker_value_types_test.dart',
      'test/components/picker/picker_consumers_theme_test.dart',
      'test/components/picker/t_picker_theme_test.dart',
      'test/components/picker/t_picker_types_test.dart',
      'test/components/picker/t_picker_widget_test.dart',
      'test/components/picker/wheel_column_test.dart',
      'test/components/date_time_picker/t_date_time_picker_wheel_test.dart',
    ],
    exampleTests: ['test/picker/picker_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Picker Demo',
        workingDirectory: 'example',
        testFiles: ['test/picker/picker_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'progress',
    coverageTargets: ['lib/src/components/progress/'],
    componentTests: ['test/components/progress/t_progress_test.dart'],
    exampleTests: ['test/progress/progress_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Progress Demo',
        workingDirectory: 'example',
        testFiles: ['test/progress/progress_demo_golden_test.dart'],
      ),
      VisualTestManifest(
        name: 'Progress Popup layout component',
        workingDirectory: '.',
        testFiles: [
          'test/components/theme/t_popup_progress_layout_golden_test.dart',
        ],
        kind: VisualTestKind.component,
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'date_time_picker',
    coverageTargets: ['lib/src/components/date_time_picker/'],
    componentTests: [
      'test/components/date_time_picker/t_date_time_picker_steps_test.dart',
      'test/components/picker/picker_consumers_theme_test.dart',
      'test/components/date_time_picker/t_date_time_picker_test.dart',
      'test/components/date_time_picker/t_date_time_picker_wheel_test.dart',
      'test/components/date_time_picker/t_date_time_picker_integration_test.dart',
    ],
    exampleTests: ['test/date_time_picker/date_time_picker_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'DateTimePicker Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/date_time_picker/date_time_picker_demo_golden_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'calendar',
    coverageTargets: ['lib/src/components/calendar/'],
    componentTests: [
      'test/components/calendar/t_calendar_body_test.dart',
      'test/components/calendar/t_calendar_cell_test.dart',
      'test/components/calendar/t_calendar_theme_test.dart',
      'test/components/calendar/t_calendar_widget_test.dart',
      'test/components/calendar/t_calendar_lunar_test.dart',
      'test/components/calendar/t_calendar_on_change_init_test.dart',
      'test/components/calendar/t_calendar_test.dart',
      'test/components/calendar/t_calendar_label_height_test.dart',
    ],
    exampleTests: [
      'test/calendar/lunar_info_test.dart',
      'test/calendar/calendar_demo_test.dart',
    ],
    visualTests: [
      VisualTestManifest(
        name: 'Calendar States',
        workingDirectory: '.',
        testFiles: ['test/components/calendar/t_calendar_golden_test.dart'],
        kind: VisualTestKind.component,
      ),
      VisualTestManifest(
        name: 'Calendar Demo',
        workingDirectory: 'example',
        testFiles: ['test/calendar/calendar_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'tag',
    coverageTargets: ['lib/src/components/tag/'],
    componentTests: [
      'test/components/tag/t_select_tag_test.dart',
      'test/components/tag/t_tag_test.dart',
    ],
    exampleTests: ['test/tag/tag_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Tag Demo',
        workingDirectory: 'example',
        testFiles: ['test/tag/tag_page_test.dart'],
        arguments: ['--exclude-tags', 'demo'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'popover',
    coverageTargets: ['lib/src/components/popover/'],
    componentTests: ['test/components/popover/t_popover_test.dart'],
    exampleTests: [
      'test/popover/popover_demo_test.dart',
      'test/popover/popover_page_test.dart',
    ],
    visualTests: [
      VisualTestManifest(
        name: 'Popover Demo',
        workingDirectory: 'example',
        testFiles: ['test/popover/popover_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'checkbox',
    coverageTargets: ['lib/src/components/checkbox/'],
    componentTests: [
      'test/components/checkbox/t_check_box_group_test.dart',
      'test/components/checkbox/t_checkbox_test.dart',
    ],
    visualTests: [
      VisualTestManifest(
        name: 'Checkbox Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/checkbox/checkbox_page_test.dart',
          'test/checkbox/checkbox_alignment_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'collapse',
    coverageTargets: ['lib/src/components/collapse/'],
    componentTests: [
      'test/components/collapse/t_collapse_test.dart',
      'test/components/collapse/t_collapse_misc_test.dart',
    ],
    exampleTests: ['test/collapse/collapse_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Collapse Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/collapse/collapse_demo_golden_test.dart',
          'test/collapse/collapse_closed_golden_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'divider',
    coverageTargets: ['lib/src/components/divider/'],
    componentTests: ['test/components/divider/t_divider_test.dart'],
    exampleTests: ['test/divider/divider_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Divider Demo',
        workingDirectory: 'example',
        testFiles: ['test/divider/divider_demo_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'empty',
    coverageTargets: ['lib/src/components/empty/'],
    componentTests: ['test/components/empty/t_empty_test.dart'],
    exampleTests: ['test/empty/empty_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Empty Demo',
        workingDirectory: 'example',
        testFiles: ['test/empty/empty_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'image_viewer',
    coverageTargets: ['lib/src/components/image_viewer/'],
    componentTests: ['test/components/image_viewer/t_image_viewer_test.dart'],
    exampleTests: ['test/image_viewer/image_viewer_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'ImageViewer Demo',
        workingDirectory: 'example',
        testFiles: ['test/image_viewer/image_viewer_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'dialog',
    coverageTargets: ['lib/src/components/dialog/'],
    componentTests: [
      'test/components/dialog/t_dialog_test.dart',
      'test/components/dialog/t_dialog_action_layout_test.dart',
    ],
    exampleTests: ['test/dialog/dialog_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Dialog Popup Consumer',
        workingDirectory: '.',
        testFiles: ['test/components/theme/t_popup_consumers_golden_test.dart'],
        kind: VisualTestKind.component,
        // Keep the repaired TD text-slot contract in the visual gate.
        arguments: [
          '--plain-name',
          'dialog keeps the shared Popup visual contract',
        ],
      ),
      VisualTestManifest(
        name: 'Dialog Demo',
        workingDirectory: 'example',
        testFiles: ['test/dialog/dialog_page_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'dropdown_menu',
    coverageTargets: ['lib/src/components/dropdown_menu/'],
    componentTests: [
      'test/components/dropdown_menu/t_dropdown_item_test.dart',
      'test/components/dropdown_menu/t_dropdown_menu_test.dart',
    ],
    exampleTests: ['test/dropdown_menu/dropdown_menu_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'DropdownMenu Demo',
        workingDirectory: 'example',
        testFiles: ['test/dropdown_menu/dropdown_menu_page_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'drawer',
    coverageTargets: ['lib/src/components/drawer/'],
    componentTests: [
      'test/components/drawer/t_drawer_test.dart',
      'test/components/drawer/t_drawer_token_transition_test.dart',
      'test/theme/theme_implements_compatibility_test.dart',
    ],
    exampleTests: ['test/drawer/drawer_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Drawer Demo',
        workingDirectory: 'example',
        testFiles: ['test/drawer/drawer_demo_golden_test.dart'],
      ),
      VisualTestManifest(
        name: 'Drawer Popup Consumer',
        workingDirectory: '.',
        testFiles: ['test/components/theme/t_popup_consumers_golden_test.dart'],
        kind: VisualTestKind.component,
        // Keep the existing ActionSheet filter; see CI Spec 080.
        arguments: [
          '--plain-name',
          'drawer keeps the shared Popup visual contract',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'fab',
    coverageTargets: ['lib/src/components/fab/'],
    componentTests: [
      'test/components/fab/t_fab_bounds_test.dart',
      'test/components/fab/t_fab_layout_test.dart',
      'test/components/fab/t_fab_test.dart',
    ],
    exampleTests: ['test/fab/fab_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Fab Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/fab/fab_demo_test.dart',
          'test/fab/fab_structure_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'footer',
    coverageTargets: ['lib/src/components/footer/'],
    componentTests: ['test/components/footer/t_footer_test.dart'],
    exampleTests: ['test/footer/footer_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Footer Demo',
        workingDirectory: 'example',
        testFiles: ['test/footer/footer_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'indexes',
    coverageTargets: ['lib/src/components/indexes/'],
    componentTests: [
      'test/components/indexes/sticky_header/sticky_header_test.dart',
      'test/components/indexes/t_indexes_test.dart',
      'test/components/indexes/t_indexes_scroll_test.dart',
    ],
    exampleTests: ['test/indexes/indexes_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Indexes Demo',
        workingDirectory: 'example',
        testFiles: ['test/indexes/indexes_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'image',
    coverageTargets: ['lib/src/components/image/'],
    componentTests: ['test/components/image/t_image_test.dart'],
    exampleTests: ['test/image/image_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Image Component',
        workingDirectory: '.',
        testFiles: ['test/components/image/t_image_golden_test.dart'],
        kind: VisualTestKind.component,
      ),
      VisualTestManifest(
        name: 'Image Demo',
        workingDirectory: 'example',
        testFiles: ['test/image/image_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'refresh',
    coverageTargets: [
      'lib/src/components/refresh/t_pull_down_refresh.dart',
      'lib/src/components/refresh/t_pull_down_refresh_controller.dart',
      'lib/src/components/refresh/t_pull_down_refresh_texts.dart',
    ],
    componentTests: ['test/components/refresh/t_refresh_test.dart'],
    exampleTests: [
      'test/refresh/pull_down_refresh_demo_test.dart',
      'test/refresh/pull_down_refresh_page_test.dart',
    ],
    visualTests: [
      VisualTestManifest(
        name: 'PullDownRefresh Demo',
        workingDirectory: 'example',
        testFiles: ['test/refresh/pull_down_refresh_demo_golden_test.dart'],
      ),
      VisualTestManifest(
        name: 'PullDownRefresh Component',
        workingDirectory: '.',
        testFiles: ['test/components/refresh/t_refresh_golden_test.dart'],
        kind: VisualTestKind.component,
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'rate',
    coverageTargets: ['lib/src/components/rate/'],
    componentTests: ['test/components/rate/t_rate_test.dart'],
    exampleTests: ['test/rate/rate_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Rate Demo',
        workingDirectory: 'example',
        testFiles: ['test/rate/rate_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'result',
    coverageTargets: ['lib/src/components/result/'],
    componentTests: ['test/components/result/t_result_test.dart'],
    exampleTests: ['test/result/result_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Result Demo',
        workingDirectory: 'example',
        testFiles: ['test/result/result_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'tab_bar',
    coverageTargets: ['lib/src/components/tabbar/'],
    componentTests: [
      'test/components/tabbar/t_tab_bar_test.dart',
      'test/components/tabbar/t_api_compatibility_test.dart',
      'test/components/tabbar/t_tab_bar_menu_callback_test.dart',
      'test/theme/theme_implements_compatibility_test.dart',
    ],
    exampleTests: ['test/tab_bar/tab_bar_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'TabBar Component',
        workingDirectory: '.',
        testFiles: ['test/components/tabbar/t_tab_bar_golden_test.dart'],
        kind: VisualTestKind.component,
      ),
      VisualTestManifest(
        name: 'TabBar Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/tab_bar/tab_bar_demo_golden_test.dart',
          'test/tab_bar/tab_bar_custom_menu_golden_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'navbar',
    coverageTargets: ['lib/src/components/navbar/'],
    componentTests: [
      'test/components/navbar/t_navbar_label_layout_test.dart',
      'test/components/navbar/t_nav_bar_test.dart',
      'test/components/navbar/t_nav_bar_text_layout_test.dart',
      'test/components/navbar/t_navbar_test.dart',
    ],
    exampleTests: ['test/navbar/navbar_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'NavBar Component',
        workingDirectory: '.',
        testFiles: [
          'test/components/navbar/t_nav_bar_safe_area_golden_test.dart',
        ],
        kind: VisualTestKind.component,
      ),
      VisualTestManifest(
        name: 'NavBar Demo',
        workingDirectory: 'example',
        testFiles: ['test/navbar/navbar_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'tabs',
    coverageTargets: [
      'lib/src/components/tabs/t_horizontal_tab_bar.dart',
      'lib/src/components/tabs/t_tab.dart',
      'lib/src/components/tabs/t_tab_bar.dart',
      'lib/src/components/tabs/t_tab_bar_theme_data.dart',
      'lib/src/components/tabs/t_tab_bar_view.dart',
    ],
    componentTests: [
      'test/components/tabs/t_horizontal_tab_bar_test.dart',
      'test/components/tabs/t_tab_bar_test.dart',
      'test/components/tabs/t_tabs_content_constraints_test.dart',
      'test/components/tabs/t_tab_test.dart',
    ],
    exampleTests: ['test/tabs/tabs_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Tabs Component',
        workingDirectory: '.',
        testFiles: [
          'test/components/tabs/t_tab_golden_test.dart',
          'test/components/tabs/t_tag_padding_golden_test.dart',
        ],
        kind: VisualTestKind.component,
      ),
      VisualTestManifest(
        name: 'Tabs Demo',
        workingDirectory: 'example',
        testFiles: ['test/tabs/tabs_page_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'swiper',
    coverageTargets: ['lib/src/components/swiper/'],
    componentTests: ['test/components/swiper/t_swiper_test.dart'],
    exampleTests: ['test/swiper/swiper_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Swiper Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/swiper/swiper_demo_golden_test.dart',
          'test/swiper/swiper_next_page_golden_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'skeleton',
    coverageTargets: ['lib/src/components/skeleton/'],
    componentTests: ['test/components/skeleton/t_skeleton_test.dart'],
    exampleTests: ['test/skeleton/skeleton_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Skeleton Demo',
        workingDirectory: 'example',
        testFiles: ['test/skeleton/skeleton_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'time_counter',
    coverageTargets: ['lib/src/components/time_counter/'],
    componentTests: ['test/components/time_counter/t_time_counter_test.dart'],
    exampleTests: ['test/time_counter/time_counter_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'TimeCounter Demo',
        workingDirectory: 'example',
        testFiles: ['test/time_counter/time_counter_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'icon',
    coverageTargets: ['lib/src/components/icon/'],
    componentTests: ['test/components/icon/t_icon_test.dart'],
    exampleTests: ['test/icon/icon_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Icon Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/icon/icon_demo_test.dart',
          'test/icon/icon_structure_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'link',
    coverageTargets: ['lib/src/components/link/'],
    componentTests: [
      'test/components/link/t_link_resolve_test.dart',
      'test/components/link/t_link_test.dart',
      'test/components/link/t_link_theme_test.dart',
      'test/components/link/t_link_widget_test.dart',
    ],
    visualTests: [
      VisualTestManifest(
        name: 'Link Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/link/link_demo_test.dart',
          'test/link/link_structure_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'loading',
    coverageTargets: ['lib/src/components/loading/'],
    componentTests: [
      'test/components/loading/t_activity_indicator_test.dart',
      'test/components/loading/t_circle_indicator_test.dart',
      'test/components/loading/t_loading_test.dart',
    ],
    exampleTests: ['test/loading/loading_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Loading Demo',
        workingDirectory: 'example',
        testFiles: ['test/loading/loading_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'message',
    coverageTargets: ['lib/src/components/message/'],
    componentTests: ['test/components/message/t_message_test.dart'],
    exampleTests: ['test/message/message_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Message Demo',
        workingDirectory: 'example',
        testFiles: ['test/message/message_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'notice_bar',
    coverageTargets: ['lib/src/components/notice_bar/'],
    componentTests: ['test/components/notice_bar/t_notice_bar_test.dart'],
    exampleTests: ['test/notice_bar/notice_bar_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'NoticeBar Demo',
        workingDirectory: 'example',
        testFiles: ['test/notice_bar/notice_bar_page_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'popup',
    coverageTargets: [
      'lib/src/components/popup/',
      // The shared toolbar text-style bridge is exercised by Popup tests.
      'lib/src/util/t_toolbar_pressable.dart',
    ],
    componentTests: [
      'test/components/popup/t_feedback_theme_data_test.dart',
      'test/components/popup/t_popup_options_contract_test.dart',
      'test/components/popup/t_popup_theme_test.dart',
      'test/components/popup/t_popup_widget_test.dart',
      'test/components/popup/t_popup_coverage_test.dart',
      'test/components/popup/t_popup_layout_test.dart',
      'test/components/popup/t_popup_options_test.dart',
      'test/components/popup/t_popup_route_test.dart',
      'test/components/popup/t_popup_test.dart',
    ],
    exampleTests: ['test/popup/popup_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Popup Demo',
        workingDirectory: 'example',
        testFiles: ['test/popup/popup_demo_golden_test.dart'],
      ),
      VisualTestManifest(
        name: 'Popup Progress layout component',
        workingDirectory: '.',
        testFiles: [
          'test/components/theme/t_popup_progress_layout_golden_test.dart',
        ],
        kind: VisualTestKind.component,
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'radio',
    coverageTargets: ['lib/src/components/radio/'],
    componentTests: [
      'test/components/radio/t_radio_test.dart',
      'test/components/radio/t_radio_theme_contract_test.dart',
    ],
    exampleTests: ['test/radio/radio_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Radio Demo',
        workingDirectory: 'example',
        testFiles: ['test/radio/radio_page_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'table',
    coverageTargets: ['lib/src/components/table/'],
    componentTests: ['test/components/table/t_table_test.dart'],
    exampleTests: ['test/table/table_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Table API states',
        workingDirectory: '.',
        testFiles: ['test/components/table/t_table_golden_test.dart'],
        kind: VisualTestKind.component,
      ),
      VisualTestManifest(
        name: 'Table Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/table/table_demo_golden_test.dart',
          'test/table/table_interaction_golden_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'text',
    coverageTargets: ['lib/src/components/text/'],
    componentTests: [
      'test/components/text/t_font_loader_test.dart',
      'test/components/text/t_text_resolve_test.dart',
      'test/components/text/t_single_line_leading_test.dart',
      'test/components/text/t_component_centering_test.dart',
      'test/components/text/t_text_style_scope_test.dart',
      'test/components/text/t_text_label_slot_test.dart',
      'test/components/text/t_text_label_frame_test.dart',
      'test/components/text/t_text_test.dart',
    ],
    visualTests: [
      VisualTestManifest(
        name: 'Text Demo',
        workingDirectory: 'example',
        testFiles: ['test/text/text_demo_test.dart'],
      ),
      VisualTestManifest(
        name: 'Component centering states',
        workingDirectory: '.',
        kind: VisualTestKind.component,
        testFiles: [
          'test/components/text/t_component_centering_golden_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'search',
    coverageTargets: ['lib/src/components/search/'],
    componentTests: [
      'test/components/search/t_search_label_layout_test.dart',
      'test/components/search/t_search_test.dart',
    ],
    exampleTests: ['test/search/search_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Search Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/search/search_demo_test.dart',
          'test/search/search_structure_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'steps',
    coverageTargets: ['lib/src/components/steps/'],
    componentTests: [
      'test/components/steps/t_steps_test.dart',
      'test/components/steps/t_steps_vertical_item_test.dart',
      'test/components/steps/t_steps_widget_test.dart',
    ],
    exampleTests: ['test/steps/steps_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Steps Demo',
        workingDirectory: 'example',
        testFiles: ['test/steps/steps_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'sidebar',
    coverageTargets: ['lib/src/components/sidebar/'],
    componentTests: [
      'test/components/sidebar/t_sidebar_test.dart',
      'test/components/sidebar/t_sidebar_theme_test.dart',
      'test/components/sidebar/t_sidebar_widget_test.dart',
    ],
    exampleTests: [
      'test/sidebar/sidebar_anchor_test.dart',
      'test/sidebar/sidebar_demo_test.dart',
      'test/sidebar/sidebar_page_test.dart',
    ],
    visualTests: [
      VisualTestManifest(
        name: 'SideBar Demo',
        workingDirectory: 'example',
        testFiles: ['test/sidebar/sidebar_demo_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'slider',
    coverageTargets: ['lib/src/components/slider/'],
    componentTests: [
      'test/components/slider/t_slider_test.dart',
      'test/components/slider/t_slider_geometry_test.dart',
      'test/components/slider/t_slider_constraints_test.dart',
    ],
    exampleTests: ['test/slider/slider_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Slider Component',
        workingDirectory: '.',
        testFiles: ['test/components/slider/t_slider_golden_test.dart'],
        kind: VisualTestKind.component,
      ),
      VisualTestManifest(
        name: 'Slider Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/slider/slider_demo_golden_test.dart',
          'test/slider/slider_endpoint_golden_test.dart',
          'test/slider/slider_boundary_golden_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'stepper',
    coverageTargets: ['lib/src/components/stepper/'],
    componentTests: [
      'test/components/stepper/t_stepper_test.dart',
      'test/components/stepper/t_stepper_contract_test.dart',
    ],
    exampleTests: ['test/stepper/stepper_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Stepper Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/stepper/stepper_demo_golden_test.dart',
          'test/stepper/stepper_incremented_golden_test.dart',
        ],
      ),
      VisualTestManifest(
        name: 'Stepper Component',
        workingDirectory: '.',
        testFiles: ['test/components/stepper/t_stepper_golden_test.dart'],
        kind: VisualTestKind.component,
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'switch',
    coverageTargets: ['lib/src/components/switch/'],
    componentTests: [
      'test/components/switch/t_switch_test.dart',
      'test/components/switch/t_switch_typography_test.dart',
      'test/components/switch/t_cupertino_switch_test.dart',
    ],
    exampleTests: ['test/switch/switch_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Switch Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/switch/switch_demo_test.dart',
          'test/switch/switch_structure_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'tree_select',
    coverageTargets: ['lib/src/components/tree/'],
    componentTests: ['test/components/tree/t_tree_select_test.dart'],
    exampleTests: ['test/tree_select/tree_select_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'TreeSelect Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/tree_select/tree_select_demo_golden_test.dart',
          'test/tree_select/tree_select_changed_golden_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'upload',
    coverageTargets: ['lib/src/components/upload/'],
    componentTests: ['test/components/upload/t_upload_test.dart'],
    exampleTests: ['test/upload/upload_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Upload Demo',
        workingDirectory: 'example',
        testFiles: ['test/upload/upload_demo_test.dart'],
      ),
      VisualTestManifest(
        name: 'Upload Component',
        workingDirectory: '.',
        testFiles: ['test/components/upload/t_upload_golden_test.dart'],
        kind: VisualTestKind.component,
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'form',
    coverageTargets: ['lib/src/components/form/'],
    componentTests: ['test/components/form/t_form_test.dart'],
    exampleTests: ['test/form/form_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Form Demo',
        workingDirectory: 'example',
        testFiles: ['test/form/form_demo_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'input',
    coverageTargets: ['lib/src/components/input/'],
    componentTests: [
      'test/components/input/t_input_test.dart',
      'test/components/input/t_input_theme_test.dart',
    ],
    exampleTests: ['test/input/input_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Input Demo',
        workingDirectory: 'example',
        testFiles: ['test/input/input_demo_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'textarea',
    coverageTargets: ['lib/src/components/textarea/'],
    componentTests: ['test/components/textarea/t_textarea_test.dart'],
    exampleTests: ['test/textarea/textarea_page_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Textarea Demo',
        workingDirectory: 'example',
        testFiles: ['test/textarea/textarea_page_golden_test.dart'],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'theme',
    coverageTargets: [
      'lib/src/theme/t_theme.dart',
      'lib/src/theme/basic.dart',
      'lib/src/theme/t_radius.dart',
      'lib/src/theme/t_sizes.dart',
      'lib/src/theme/t_size_defaults.dart',
      'lib/src/theme/t_token_double_lerp.dart',
      'lib/src/theme/t_shadows.dart',
      'lib/src/theme/t_overlay_themes.dart',
      'lib/src/theme/t_internal_material.dart',
    ],
    componentTests: [
      'test/acceptance/theme_acceptance_test.dart',
      'test/theme/theme_test.dart',
      'test/theme/theme_copy_with_test.dart',
      'test/theme/font_json_test.dart',
      'test/theme/overlay_themes_test.dart',
      'test/theme/component_token_ownership_test.dart',
      'test/theme/token_default_transition_test.dart',
      'test/theme/t_theme_extensions_test.dart',
      'test/components/theme/t_colors_test.dart',
      'test/components/theme/t_material_theme_priority_test.dart',
      'test/components/theme/t_resource_delegate_test.dart',
      'test/components/theme/t_theme_test.dart',
      'test/components/theme/t_internal_material_test.dart',
      'test/components/theme/t_strict_material_boundary_test.dart',
    ],
    exampleTests: ['test/theme/theme_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Theme Component',
        workingDirectory: '.',
        testFiles: ['test/components/theme/t_m3_isolation_golden_test.dart'],
        kind: VisualTestKind.component,
      ),
      VisualTestManifest(
        name: 'Theme Demo and Demo infrastructure',
        workingDirectory: 'example',
        testFiles: [
          'test/theme/theme_demo_test.dart',
          ...demoInfrastructureGoldens,
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'toast',
    exampleTests: [
      'test/toast/toast_demo_test.dart',
      'test/toast/toast_structure_test.dart',
    ],
    coverageTargets: ['lib/src/components/toast/'],
    componentTests: ['test/components/toast/t_toast_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'Toast viewport',
        workingDirectory: '.',
        kind: VisualTestKind.component,
        testFiles: ['test/components/toast/t_toast_viewport_golden_test.dart'],
      ),
      VisualTestManifest(
        name: 'Toast Demo',
        workingDirectory: 'example',
        testFiles: [
          'test/toast/toast_demo_test.dart',
          'test/toast/toast_structure_test.dart',
        ],
      ),
    ],
  ),
  ComponentTestManifest(
    name: 'swipe_cell',
    coverageTargets: ['lib/src/components/swipe_cell/'],
    componentTests: [
      'test/components/swipe_cell/t_swipe_cell_auto_extent_test.dart',
      'test/components/swipe_cell/t_swipe_cell_inherited_test.dart',
      'test/components/swipe_cell/t_swipe_cell_test.dart',
    ],
    exampleTests: ['test/swipe_cell/swipe_cell_demo_test.dart'],
    visualTests: [
      VisualTestManifest(
        name: 'SwipeCell actions',
        workingDirectory: '.',
        testFiles: ['test/components/swipe_cell/t_swipe_cell_golden_test.dart'],
        kind: VisualTestKind.component,
      ),
      VisualTestManifest(
        name: 'SwipeCell Demo',
        workingDirectory: 'example',
        testFiles: ['test/swipe_cell/swipe_cell_demo_golden_test.dart'],
      ),
    ],
  ),
];
