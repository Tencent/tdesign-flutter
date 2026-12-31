# Toast 验证范围与结论

<a id="record-004-contract-alignment"></a>
<a id="record-006-overlay-config-and-placement"></a>
<a id="record-054-overlay-pointer"></a>

## 本次范围

2026-10-20 原记录整理；未重跑组件、Golden、设备或远端CI。以下结论仅限原候选与范围。

## 已有验证结论

| 原记录范围 | 原文可追溯标识与环境 | 有界结论 |
| --- | --- | --- |
| Toast：默认背景色与默认时长对齐 TDesign Mobile | `1e9df09b`、`2e523a30`；Flutter 3.32.0 | 组件与布局：未提取到可独立确认的通过结论；静态检查：未提取到可独立确认的通过结论；设备：仅按下文的实际操作与未覆盖范围解释 |
| Toast：新增可见遮罩（showOverlay / TOverlayConfig）与展示位置（placement）对齐 TDesign Mobile | 未绑定唯一完整候选 SHA；Flutter 3.32.0 | 组件与布局：有明确通过记录（限原范围）；Demo 与消费：有明确通过记录（限原范围）；静态检查：有明确通过记录（限原范围） |
| Toast 时长、位置与背景交互契约 | `e724cd0c4`、`21e47eeeb1115ff62883c4e7322c1104ac1c4ac8790cb680e12976612a750ebc`、`5c66ed07`；Flutter 3.32.0 | 组件与布局：有明确通过记录（限原范围）；Demo 与消费：有明确通过记录（限原范围）；静态检查：有明确通过记录（限原范围）；Golden：有明确通过记录（限原范围）；设备：仅按下文的实际操作与未覆盖范围解释 |

各标识可能对应不同阶段，不能合成一次完整验证；候选或日志缺失时仍需复核。

## 验证范围与未覆盖项

以下保留各事项原有的文字验收结论与未覆盖项。本次未重新执行组件验收；历史截图及独立对比附件已移除。

- 淡入淡出动画、同 ID 替换闪烁优化未纳入本次范围，后续可单独评估。
- `showClose` / `onClose` 关闭按钮能力未纳入本次范围。
- 本 Spec 对应的 PR #16、#17 仍处于 Review / 待合并状态，人工设备验收待执行。

## 必要证据与追溯

未绑定唯一候选的结果不作为当前通过证明；旧命令与流水由Git历史追溯。

当前待办见 [tasks.md](./tasks.md)；实际执行入口见[贡献规范](../../../CONTRIBUTING.md#组件测试与-ci-回归门禁)。清理不关闭未完成项。

## 文字槽验收

范围：普通/加载自定义文案、布局包装、显式与局部样式，以及实际 Overlay 调用点的原生段落继承。

最终候选、双版本功能与视觉结果集中记录在 [Theme 文字槽验收](../../engineering/048-Theme-configuration-contracts/acceptance.md#自定义文字槽统一验收2026-10-22)，本组件不重复保存验证流水。既有设备及设计待办继续保留；本地结果不替代当前候选的远端 CI 或真机验证，截图不存 Spec。

## 1.0.1 overlay-lifecycle 独立候选（2026-10-23）

- 基线 develop `071efaba0111d868efe0b6a7ce55f6f784069a62`，直接基于基线，不依赖其他修复分支。只包含本组源码、已登记回归、生成 API 与 Spec；不纳入后续 API 兼容别名/废弃迁移。
- macOS arm64；Flutter 3.32.0 / 3.47.7（官方 stable ref `abaf9c523780a608bd46686fd5e53740a07077f8` 与已安装高版本一致）。两 SDK 使用独立依赖解析、构建目录，分别离线解析组件包与 Example 的依赖。锁文件指纹保存在[验证数据](../007-Feedback-Loading/evidence/1.0.1-independent.json)。
- 变更的生产源码、测试及生成 API 按排序路径/NUL/文件字节 SHA-256：`bc364580756e64147fee5ba3c17526eba31affd85f790bdea5cca226e6459bca`；其相对基线的二进制 diff SHA-256：`d9f3c2b9a5612dee54ec322249bb4d11040a6e9b146550bdb97586bb675c776b`。双版本相关输入逐文件一致。验收文案和证据文件不纳入自引用指纹。
- 每 SDK：本组 manifest 中 5 个组件文件共 215 项通过；4 个 Example 文件共 19 项通过；三份调度器自测 30 项通过。严格 analyze 零诊断；API 生成并检查 57 份；示例片段 --check 通过。未沿用旧总补丁计数。
- 本组件生产覆盖率：3.32.0 287/300 = 95.67%；3.47.7 287/300 = 95.67%，均通过 95% 门禁。范围来自 manifest coverageTargets，数据按本组功能测试合并运行后分别过滤，不混入 Demo 或其他组件。
- 入口：在 tdesign-component 中分别用各 SDK 执行 `flutter test --no-pub --coverage --reporter expanded <manifest.componentTests>`、`dart run tool/check_component_coverage.dart toast`、`flutter analyze --no-pub --fatal-infos`；调度器自测为 check_component_coverage_test / run_component_regression_test / run_visual_regression_test 三个 test/tool 文件。Example 使用 `flutter test --no-pub --exclude-tags golden --dart-define=TDESIGN_DEMO_TEST_MODULES=false <manifest.exampleTests>`。清单的实际文件集及日志摘要见验证数据。
- API 通过 AST 对比旧公开构造参数、属性、方法签名和默认值；仅 BackTop 允许新增可选 onCompleted。新测试均在原 manifest 登记的文件内，GitHub test-build.yml 调用公共组件和 Example runner，三份调度器自测确认清单一致。
- 最终 Review 通过，无阻塞问题。核对 Message 重复 dismiss 与回调次数、Loading 普通/遮挡后卸载且无后续 show/dismiss 的直接 dispose 断言、Toast 遮挡/State 重建及同 ID 新旧会话隔离。内容 Entry 的 maintainState 未改变，独立哨兵不接收交互；卸载后的微任务复核 owner，过期清理按实例身份隔离。公开签名、原默认值、匿名替换及全局唯一规则保留。
- 原始日志、LCOV、锁文件与独立补丁保存在工作区外层 `artifacts/pr1148-independent/01-overlay-lifecycle/`，与本记录的指纹绑定；摘要随分支保留在验证数据中。未执行设备、正式 Linux Golden 或远端 CI；改动不涉及绘制/布局/Theme/字体，未更新图片基线。历史视觉/设备任务继续按原 tasks 保留，不据本次功能验收核销。未推送、创建 PR 或发布。

## PR #1281：显式多行与矮视口边界

- 对照候选为 `c2ba5f734312861393a1149f61394d6caac0cc04`；本次 Toast 生产文件 SHA-256 为 `caae361290c934aa19072fa5a5e86ecc71c808e3534366a5836a323fb6bab629`。公开参数、默认一行、横纵最大宽度及完整字号保持不变；正常空间仍按 25% / 45% / 75% 定位，仅越界时夹取纵向偏移。
- Flutter 3.32.0 / 3.50.1，macOS：`test/components/toast/t_toast_test.dart` 各 193 项、三个 `test/tool/` 调度器文件各合计 30 项、清单内两个 Toast Example 文件非 Golden 各合计 2 项通过；严格 `flutter analyze --no-pub --fatal-infos` 均零诊断。Toast 覆盖率均为 321/335 = 95.82%，通过 95% 门禁；API 生成器 `node tool/generate_api.mjs --check` 检查 57 份文档通过。
- 新增功能矩阵覆盖横纵图文、top/middle/bottom、1/2/3 倍、160/640 dp 宽度与 320/400 dp 矮视口；独立断言气泡及文字位于真实 Overlay 内、四行完整、字号未压缩。另覆盖正常空间的首选中心、视口连续缩放后的重排，以及默认值与显式 `maxLines: 1` 尺寸和单行表现一致。修复前边界矩阵 36 项中 18 项失败，修复后全部通过。
- Android 真机系统字体：通过实际组件调用，在内嵌 320×320 dp 横向 / 320×400 dp 纵向 Overlay 中捕获三个位置、1/2/3 倍的 18 组前后效果。字号由应用内 `TextScaler` 提供，未改变系统设置。修复后已核对四行完整及边界；该证据不代表内容超过整个 Overlay 高度时仍能完整展示，也不替代 iOS 系统字体验收。
- Flutter 3.32.0 Linux arm64：新增 [聚焦视觉回归](../../../tdesign-component/test/components/toast/t_toast_viewport_golden_test.dart)及同目录 `goldens/toast_viewport_{horizontal,vertical}_{light,dark}.png`，按三个位置×三个字号构成矩阵；固定字体、DPR、视口及主题。生成后不带更新参数复测 4 项通过，默认精确比较、差异为零。视觉入口已登记到 `component_test_manifest.dart`。
- 既有 Toast Demo 的 22 张 Linux 实际图在修复前后 SHA-256 逐张一致。它们与既有 CI 基线的少量像素差异在对照源码下同样存在，本次未改写旧基线；远端正式 Golden 和构建以 PR 最新 CI 为准。未据本轮结果核销旧的设计对齐或完整平台验收待办。

### 完整显示与超限省略 Golden

- 基于 `6c8a0baef526c67d4f38c197114811c3a0ee211a` 扩充测试；测试及四张基线相对该检查点的二进制 diff SHA-256 为 `95aa6b5fba207b56e6b56924da2178b07b5682ec3eabef30db8ebe13dd93ab76`。本轮不修改生产源码、默认值或公开 API，沿用上节 Toast 生产文件指纹。
- 保留三个位置×三个字号×横纵布局×明暗主题的 36 个完整显示场景；每种主题/布局追加默认单行超宽、自动折行超三行、手动换行超三行三个代表场景，共 48 个。省略号在固定字体的实际截图中可见；原四张图片中完整显示区域与上一检查点逐像素一致，不降低比较精度。
- `t_toast_viewport_golden_test.dart` 从四个独立宿主合为一次宿主构建及渲染，以四个 RepaintBoundary 顺序比较原四张图片；字体仅加载一次。仍使用已登记视觉入口，功能断言保留在 `t_toast_test.dart`，补充横纵布局 1/2/3 倍下自动折行/手动换行的行数、边界和完整语义断言。Flutter 3.32.0 / 3.50.1 功能测试各 199 项通过，严格静态分析零诊断。
- Linux arm64、Flutter 3.32.0：审阅实际图后更新四张基线，无更新参数复测通过。相同环境每方案运行四次，排除首轮后三次端到端耗时中位数从 2.419 秒降至 2.201 秒（约 9%），场景数增加 33%；该结果仅描述此环境的样本，不承诺所有 CI 主机耗时相同。

## 实例最大宽度（#1286）

- 基线 develop `4057542ed`，Flutter 3.32.0。
- 新增 `maxWidth` 实例参数，优先级为实例参数 > `TToastThemeData.maxWidth` > 内置默认。
- 单测断言 showText 实例 `maxWidth` 覆盖默认、主题 240 与实例 200 并存时以实例为准、showFail 传 `maxWidth: 280` 时宽度大于默认 185 且不超过 280。
- 本地 `flutter analyze --fatal-infos` 无诊断；toast 组件测试全部通过；`sh demo_tool/all_build.sh` 生成的 API 文档包含全部 show 方法的 `maxWidth`。
