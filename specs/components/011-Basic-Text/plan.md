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

## 当前本地文字布局实现与验证

新增不导出的内部 TTextLabelSlot，共享默认单行 leading、原生 strut 与段落高度保留；以真实 TextScaler 和原生文字 run 包络供文字 Avatar 计算空间。显式排版保留控制权。全局 Text/TText 实现和公开契约不变。NavBar 的标题上限是组件自己的策略，其他组件不继承该上限。

先验证注册的组件回归与公共接口消费方，再跑 Flutter 3.32.0/3.47.8 严格 analyze 和生产覆盖率。真实 Android 与 iOS 模拟器使用系统字体及应用内 1/2/3 倍缩放，核对行框、有效字号、正文位置、基线与组内滚动。Linux Golden 单独验收，不在 macOS 更新基线。
