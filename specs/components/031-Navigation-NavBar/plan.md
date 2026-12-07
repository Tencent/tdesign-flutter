# NavBar 实施方案

## 实现组织

实例表达标题、动作和状态，内容区域使用 Widget 组合，主题只管理具体视觉。

保留返回及安全区的 Flutter 行为，不机械增加平台模板能力。

## 影响范围

| 范围 | 实际入口 | 维护要求 |
| --- | --- | --- |
| 生产实现 | [tdesign-component/lib/src/components/navbar](../../../tdesign-component/lib/src/components/navbar) | 按 spec.md 的最终方案维护配置、状态和布局 |
| 测试与消费者 | [tdesign-component/test/components/navbar](../../../tdesign-component/test/components/navbar) | 对默认、覆盖、重建和直接组合消费者补充真实断言 |

## 实施顺序与验证

1. 先明确最终方案、接口变化与调用方边界；新增设计决策回写 spec.md。
2. 同步实现、公开注释、消费示例和测试；生成物只从源码生成。
3. 围绕该职责的默认、显式配置、状态变化、异常与生命周期做真实验证；按适用范围执行双 SDK、Golden、设备或交付检查。
4. 结果绑定候选、环境和必要证据，更新 acceptance.md；真实剩余工作只在 tasks.md 维护。

本次文档整理不执行上述实现或候选验收，不据旧命令流水推定当前检查通过。

<a id="source-082"></a>

## 082 · 文字默认值实现

在title内提供已有标题样式并保留单行省略；其余内容槽不扩展。全局文字实现不变；同步公开注释、生成API、主题指南及迁移说明，双版本功能/覆盖率/分析后在Linux3.32精确比较原基线，不能以另一组件或混合分支结果替代。

## 受限布局补充验证

补齐窄标题省略、Flexible 复合标题、主副标题及足够高度下的文字缩放。保持全局文字隔离和显式样式优先；只修复验证确认的组件缺陷，不新增配置、不修改已有 Golden，不在 Spec 保存截图。固定高度与自定义复合内容仍由调用方提供可容纳的约束。

## 当前本地文字布局实现与验证

遵循 Flutter 官方 AppBar 的标题策略：保留 const 构造、double height=48、preferredSize=height；仅标题子树的继承字号最多放大 1.34 倍，不默认增高。标题按自然行框垂直居中，在固定标题槽内裁剪；操作区和正文不受限缩影响。显式 Text/TText.textScaler 或标题内部 MediaQuery 可覆盖限制，需要时通过已有 height 容纳。无新增 API，不依赖 ExamplePage。

先验证注册的组件回归与公共接口消费方，再跑 Flutter 3.32.0/3.47.8 严格 analyze 和生产覆盖率。真实 Android 与 iOS 模拟器使用系统字体及应用内 1/2/3 倍缩放，核对行框、有效字号、正文位置、基线与组内滚动。Linux Golden 单独验收，不在 macOS 更新基线。
