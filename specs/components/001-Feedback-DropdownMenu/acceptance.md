# DropdownMenu 验证范围与结论

<a id="record-001-anchored-overlay"></a>
<a id="record-011-official-demos"></a>

## 记录边界

以下为历史候选的验收摘要。本次只整理文档与证据元数据，未重跑组件、Golden、设备或远端 CI；不刷新历史日期、SDK、源码指纹、测试结果或待办状态。

## 已有验证结论

| 原记录范围 | 原文可追溯标识与环境 | 有界结论 |
| --- | --- | --- |
| TDropdownMenu：稳定锚定浮层与菜单切换动画 | `542d1b4c9da7e201ee9a2af35e71f67b4e79983a`；Flutter 3.32.0 | 组件与布局：未提取到可独立确认的通过结论；设备：仅按下文的实际操作与未覆盖范围解释 |
| DropdownMenu Figma、Demo 与组件契约对齐 | `fb26b8d5`、`c5ef738d`；Flutter 3.32.0 / 3.47.0 | 组件与布局：有明确通过记录（限原范围）；Demo 与消费：有明确通过记录（限原范围）；静态检查：有明确通过记录（限原范围）；Golden：有明确通过记录（限原范围）；设备：仅按下文的实际操作与未覆盖范围解释 |

各标识可能对应不同阶段，不能合成一次完整验证；候选或日志缺失时仍需复核。

## 验证范围与未覆盖项

以下保留各事项原有的文字验收结论与未覆盖项。本次未重新执行组件验收；历史截图及独立对比附件已移除。

- 未新增公共 API；单选值和多选值继续由 `value` / `values` 与回调管理，`controller` 只承担跨树开关命令，避免重复状态源。
- `placement`、overlay 配置、自定义 trigger/panel 仍有独立职责，本次不删除既有公开能力；默认视觉变化不构成公开 API 签名 breaking change。
- 历史摘要记录仿射滤镜与跨 Overlay Follower 几何分离已修复，但本记录未提供该阶段唯一对应候选的详细验收；非仿射 Impeller shader 路径与真机像素表现仍未验证，不能由当前测试推断通过。
- 向上展开、custom trigger、scrollable 与局部 Theme 属于 Flutter 扩展能力，不作为小程序公开矩阵的一对一视觉场景；组件聚焦测试继续覆盖这些路径。

普通滚动及方向翻转的断言不能替代边界拉伸验证；不以加厚接缝、扩大容差或禁用页面拉伸代替正确定位。仿射修复保留为原阶段摘要，不外推为当前候选或非仿射 Impeller 路径通过。

## 必要证据与追溯

未绑定唯一候选的结果不作为当前通过证明；旧命令与流水由Git历史追溯。

当前待办见 [tasks.md](./tasks.md)；实际执行入口见[贡献规范](../../../CONTRIBUTING.md#组件测试与-ci-回归门禁)。清理不关闭未完成项。

<a id="controller-binding-validation"></a>

## Controller 绑定联合验收入口

DropdownMenu、Form、PullDownRefresh、SwipeCell、Swiper 的历史联合验证统一维护在 [Controller 验收证据](evidence/controller-validation.md#controller-binding-validation)。原独立候选与 #1191 补充回归分开记录；旧组件卸载/换绑不破坏新 owner 的规则不等于完整共享状态隔离。

<a id="controller-api-doc-validation"></a>

五组件 Controller 注释、推荐用法及生成 API 的原始范围见 [API 文档联合验收](evidence/controller-validation.md#controller-api-doc-validation)。保留这两个锚点兼容旧链接，新的跨组件引用直接指向共享证据。

<a id="shared-controller-validation"></a>

## 共享 Controller 状态与回调隔离（2026-10-26，#1195 / #1203）

### 历史候选与审查结论

- 原审查比较 develop `304bf7d6696d2c2eb6f2d4efb604ae7ea6310f08` 与 PR head `455666bf85cb0fcad0c973163d79947c5c2af57b`；当时差异为 owner 写保护、didUpdateWidget 读隔离及对应测试，不表示当前远端状态。
- #1203 对 items 更新的修复合理，但原候选还缺少旧 trigger 和异步完成后的回调/焦点保护。本地追加补丁保留私有 API、默认行为及后绑定覆盖规则，补齐入口和恢复点校验；旧关闭操作继续清理本地浮层，失去绑定后不再派发业务回调。
- 验证时的本地候选为上述 PR head 加未提交的源码/测试 diff；完整源码、测试和 diff SHA-256、SDK 元数据、锁文件/LCOV/日志摘要见[验证数据](evidence/pr1203-shared-controller.json)。交付提交由 Git/PR 历史追溯；文档整理不改变该代码指纹，本地结果不等于远端最终 head CI 通过。

### 对照与最终结果

| 范围 | 环境 | 结果与证明范围 |
| --- | --- | --- |
| 原 PR 源码 + 最终新增的 5 项回归 | macOS arm64 / Flutter 3.47.7 | 2 通过、3 失败：旧 trigger、打开动画换绑、关闭动画换绑分别误发旧实例回调；items 禁用/删除后的关闭重开通过。确认这是原候选的边界缺口。 |
| 本地修复，全部 DropdownMenu 正式测试 | macOS arm64 / Flutter 3.32.0 | 105/105 通过；严格 analyze 零诊断；生产覆盖率 1041/1049 = 99.24%。 |
| 同一源码/测试修复，全部 DropdownMenu 正式测试 | macOS arm64 / Flutter 3.47.7 | 105/105 通过；严格 analyze 零诊断；生产覆盖率 1041/1049 = 99.24%。 |

5 项新增回归均加入现有 manifest 已登记的 t_dropdown_menu_test.dart；未新增独立测试入口。覆盖旧 trigger 回调、打开/关闭动画中换绑、旧 items 禁用与删除，以及新 owner 状态、面板、回调次数、关闭重开与请求 Future 完成。覆盖率按现有 dropdown_menu 生产目录过滤，未混入 Demo 或测试源码。

两个 SDK 还分别运行组件/视觉调度器与共享字体清单自测 25 项，全部通过；连同组件测试每 SDK 合计 130 项。此处视觉调度器自测检查登记与字体覆盖，不渲染或更新 Golden。

执行命令、独立依赖/LCOV、原始 shader 缓存失败与清理后复跑的边界保留在 [结构化证据](evidence/pr1203-shared-controller.json)。调度器自测不代表已渲染 Golden。

### 验证边界

本地测试不代表远端最终 head CI、真机或发布验证。未改变布局、绘制、Theme、公开 Demo、资源或公开 API，本事项不生成/更新 Golden，不向 specs 添加图片。原有设备和视觉待办保留；已打开面板向新 owner 自动迁移不在本事项承诺内。交付与重验待办见 [tasks.md](./tasks.md)。
