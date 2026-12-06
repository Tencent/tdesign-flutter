# Cell 验证范围与结论

## 2026-10-23 高度约束与兼容性修复

代码候选：`33eba3b67803f52d2e5f2f35a4ee02b2e5d386ef`；基于 develop `071efaba0111d868efe0b6a7ce55f6f784069a62`。本次新增的 Spec 文档不在该代码候选中；文档整理没有重新运行测试，也不改变原验证范围。源码、测试和日志指纹见 [证据摘要](./evidence/scrollable-validation.json)。

环境：macOS arm64；Flutter 3.32.0 / 3.47.7。两版本依次独立解析依赖并运行，未宣称并行或使用独立目录。

| 检查 | 3.32.0 | 3.47.7 |
| --- | --- | --- |
| Cell 组件测试 | 39 项通过 | 39 项通过 |
| 严格 analyze | 零诊断 | 零诊断 |
| Cell 生产覆盖率 | 229/232，98.71% | 229/232，98.71% |

执行入口（在 tdesign-component 内，分别使用对应 SDK）：

```text
flutter pub get --offline
flutter test --no-pub --coverage test/components/cell/t_cell_test.dart --reporter expanded
flutter analyze --no-pub --fatal-infos
dart run tool/check_component_coverage.dart cell
```

## 修复前后对照

修复前实现为合并 develop 后的 `e526fd82bcca2551f2a83c00e7484479da279ffd`，另加入同一组新增回归场景。在 Flutter 3.47.7 上运行：37 项通过、2 项失败；失败项是空组与自定义 builder 的 IntrinsicHeight 布局。修复后两项均通过，有界内部拖动及无界外层拖动场景在前后均通过。该结果不代表普通 TCell 子树普遍支持固有尺寸。

## 证据边界

原始日志位于本地工作区外层 `review-artifacts/pr1162-fix/`，不随仓库提交；本目录保存可随代码追溯的结果和指纹摘要。未执行公开 Demo 测试、设备人工走查或 Golden；未检查最终远端 CI。上述结果仅证明指定候选的自动化布局/交互、静态分析及生产行覆盖率，不代表全部视觉或发布门禁通过。后续事项集中在 tasks.md。

## 2026-12-02 卡片圆角与留白

基线为 develop `69b0fe661dc1f8496e75d47a2e861b540698d50d`。候选的 Cell 源码与组件测试 diff SHA-256 为 `e1143d93066be36394357217b393f46b2cf9a18ad66f5829276ab615422d5075`。

修复前，回归用例测得圆角容器距组边缘为 0，期望为 16 逻辑像素。修复后覆盖默认间距、零间距、自定义圆角与单元格底色，以及组边框开启和关闭时的裁切与边界。

| macOS arm64 检查 | Flutter 3.32.0 | Flutter 3.50.1 |
| --- | --- | --- |
| Cell 组件测试 | 40 项通过 | 40 项通过 |
| Cell 公开 Demo 功能测试 | 2 项通过 | 2 项通过 |
| Cell 源码与组件测试严格分析 | 零诊断 | 零诊断 |
| Cell 生产覆盖率 | 230/232，99.14% | 230/232，99.14% |

组件包运行 `flutter test --no-pub --coverage test/components/cell/t_cell_test.dart`、`flutter analyze --no-pub --fatal-infos lib/src/components/cell test/components/cell` 及 `dart run tool/check_component_coverage.dart cell`。Demo 在 `example` 下运行 `flutter test --no-pub test/cell/cell_page_test.dart --exclude-tags golden`。API 生成产物通过 `node tool/generate_api.mjs --check`。

Linux Flutter 3.32.0（x64 经 QEMU）上，原始基线通过 2 项组件 Golden 和 11 项 Demo 套件测试。候选的 2 张组件截图各有 0.79% 像素变化，深浅色卡片的可见横向范围均保持在 x=32 至 x=342。7 张 Demo 截图大小不变，差异为 0.02% 至 0.14%，集中在卡片顶部和底部的圆角区域。采用核对过的 Linux 实际渲染图更新基线后，精确比对复跑仍通过 2 项组件 Golden 和 11 项 Demo 套件测试。

组件入口为 `flutter test --no-pub test/components/cell/t_cell_golden_test.dart`。Demo 在 `example` 下按照 CI 配置运行 `flutter test test/cell/cell_page_test.dart test/cell/cell_demo_golden_test.dart --no-pub --dart-define=TDESIGN_DEMO_TEST_MODULES=false`。结果限于本地候选，未做设备验证。

## 2026-12-03 卡片组边框绘制顺序

前一版将边框移到卡片轮廓后，单元格底色仍会覆盖边框的部分弧线。本次候选的 Cell 源码与组件测试 diff SHA-256 为 `f1b2660cc2d3453c49fa28beada7de319538eda0321c71c59a987bc1c963fdb0`。

Flutter 3.32.0 和 3.50.1 各通过 40 项组件测试、2 项公开 Demo 功能测试。Cell 源码与组件测试严格分析零诊断，生产覆盖率均为 229/230（99.57%）。测试确认组边框在单元格上方绘制，边框与裁切范围重合，单元格仍保留笔画宽度对应的内边距。

Chrome 比对同一个本地复现页面，指定圆角 12 逻辑像素。本次更新使有边框的卡片四角连续。两次截图之间的 613 个差异像素均位于修复后面板的有边框卡片区域。

Linux Flutter 3.32.0 的深浅色组件 Golden 分别变化 62 和 66 个像素，差异集中在有边框卡片的四角。采用核对后的实际渲染更新两张基线，复跑精确比对 2 项均通过。

## 2026-12-03 保留卡片组外框

兼容性候选基于 develop `69b0fe661dc1f8496e75d47a2e861b540698d50d`。Cell 源码及 `t_cell_test.dart` 的 diff SHA-256 为 `19929e07081260e60a122909e689ea16bea6ab3121d43a0004d9fc36ce7f3ce9`。

Flutter 3.32.0 和 3.50.1 各通过 40 项 Cell 组件测试和 2 项公开 Demo 功能测试。Cell 源码与组件测试严格分析零诊断，生产覆盖率均为 229/230（99.57%）。新增用例覆盖默认、零和不对称内边距，并断言启用和关闭外框时单元格位置及裁切范围。

Chrome 中对照同一个本地复现页面，圆角显式设为 12 逻辑像素。关闭组外框的样例有 374 个像素变化，开启的样例有 690 个像素变化，两种样例都仅在白底区域出现差异。开启组外框后，组宽与中间留白沿用原有布局。

Linux Flutter 3.32.0 上，组件深浅色截图相比 develop 分别有 208 和 212 个差异像素，集中在单元格四角。核对后更新 2 张组件基线，复跑精确比对均通过。公开 Demo 套件的 11 项测试均通过，沿用上一候选已核对的 Demo 基线。执行入口同「卡片圆角与留白」一节，结果限于本地候选。

## 2026-12-03 卡片描边贴合白底

本次按视觉复核反馈，将开启 `groupBordered` 时的卡片描边移至单元格底色轮廓。卡片沿用原有留白及边框预留的布局尺寸，描边和裁切使用同一个矩形与圆角。普通形态沿用组容器边框。Cell 源码及 `t_cell_test.dart` 的 diff SHA-256 为 `e362fb8c4641f8cb981210f0dbe942aada2df688168d09d6ca45d1a59c040901`。

Flutter 3.32.0 和 3.50.1 各通过 40 项组件测试和 2 项公开 Demo 功能测试。Cell 源码与组件测试严格分析零诊断，生产覆盖率均为 232/233（99.57%）。Chrome 对比上一候选，2,688 个差异像素均位于开启边框的卡片样例。

Linux Flutter 3.32.0 上，组件深浅色截图的差异均局限于开启边框的样例。核对后更新 2 张组件基线，精确比对复跑均通过，公开 Demo 套件 11 项测试均通过。`node tool/generate_api.mjs --check` 通过。

执行入口同上文「卡片圆角与留白」。结果绑定该本地候选，实际交付核对见 [未完成事项](./tasks.md)。本次 Spec 同步沿用已有证据。

## 2026-12-03 CI 回归用例与测试字体

PR #1262 的 `CI / Validate` 在两版 Flutter 上报告了相同的失败。Cell 主题测试沿用组容器上的圆角查找方式，现改为读取实际裁切单元格列表的 `ClipRRect`，保留对深浅色、`radiusLarge` 和显式圆角优先级的断言。共享 Demo 测试字体检查发现新增注释中的「廓」缺少字形，公开注释与生成 API 文档统一使用「边缘」。

macOS arm64 使用 Flutter 3.32.0 和 3.50.1，分别运行 `flutter test --no-pub test/theme/component_token_ownership_test.dart test/tool/run_visual_regression_test.dart test/components/cell/t_cell_test.dart`，各 97 项通过，相关静态分析零诊断。当前候选相对 PR 基线的 Cell 源码、组件测试与主题测试 diff SHA-256 为 `7fece91467bcf765717d4e0a00002756c20f1cf6e77de8b264f3ff5e517da74c`。
