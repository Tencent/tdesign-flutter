# Text 实施方案

## 实现组织

保留 Flutter 原生 Text/TextSpan 行为，使用完整 style 和明确的 TDesign 字体预设。

移除与完整样式同义的公开字段；组合组件显式提供其内容默认样式，不猜测外部 Material 配置。

## 影响范围

| 范围 | 实际入口 | 维护要求 |
| --- | --- | --- |
| 生产实现 | [tdesign-component/lib/src/components/text](../../../tdesign-component/lib/src/components/text) | 按 spec.md 的最终方案维护配置、状态和布局 |
| 测试与消费者 | [tdesign-component/test/components/text](../../../tdesign-component/test/components/text) | 对默认、覆盖、重建和直接组合消费者补充真实断言 |

## 实施顺序与验证

1. 先明确最终方案、接口变化与调用方边界；新增设计决策回写 spec.md。
2. 同步实现、公开注释、消费示例和测试；生成物只从源码生成。
3. 围绕该职责的默认、显式配置、状态变化、异常与生命周期做真实验证；按适用范围执行双 SDK、Golden、设备或交付检查。
4. 结果绑定候选、环境和必要证据，更新 acceptance.md；真实剩余工作只在 tasks.md 维护。

本次文档整理不执行上述实现或候选验收，不据旧命令流水推定当前检查通过。

## 默认文字布局实现安排

组件默认文字槽复用内部原生行框适配器，统一单行 leading 并保留回退字体所需的段落高度。TextPainter 只测量原生文字，绘制仍由 RenderParagraph 完成；不修改全局 Text/TText 的默认行为，不公开内部适配器。Button 保留尺寸规则，NavBar 采用自己的标题缩放上限，Avatar 在固定外框内适配，三者不共享尺寸策略。

通过已有组件回归入口独立运行受影响套件与覆盖率检查，保持 95% 门槛。功能检查通过后，在 Linux Flutter 3.32.0 比对既有 Golden，仅更新已确认的预期视觉变化并用同一环境复跑。无新增公开 API。

测试组织：组件行为用例分别维护在 Avatar、Button、NavBar、Search 的测试目录；共享文字目录仅保留文字度量、行框与显式排版控制权契约。字体和宿主复用统一 fixture，组件各自独立统计覆盖率。整理保持既有断言和输入矩阵，生产实现及 Golden 不随测试移动更新。

内部实现收敛：保留行高一致时的原生直接路径，仅将回退占位路径交给原生布局及其段落缓存；不引入全局度量缓存或新的公开配置。复用既有尺寸、intrinsic、dry layout、baseline 与多语言回归，补充紧高度约束和单一语义/选择入口。双版本独立门禁通过后，不更新 Golden 基线，按相同环境对照改前改后实际图，单独说明已有平台差异。本地验证结果与远端 CI 状态分别记录，不以本地对照代替标准环境门禁。
