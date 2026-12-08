# Avatar 实施方案

## 实现组织

shape 是唯一形状选择器，foregroundColor 是组件 Theme 的单一前景入口；复杂文字通过 child 组合。

尺寸和圆角在消费处解析有效 Token 再插值，不在 Theme.lerp 中猜测中号或全局默认值。

## 影响范围

| 范围 | 实际入口 | 维护要求 |
| --- | --- | --- |
| 生产实现 | [tdesign-component/lib/src/components/avatar](../../../tdesign-component/lib/src/components/avatar) | 按 spec.md 的最终方案维护配置、状态和布局 |
| 测试与消费者 | [tdesign-component/test/components/avatar](../../../tdesign-component/test/components/avatar) | 对默认、覆盖、重建和直接组合消费者补充真实断言 |

## 实施顺序与验证

1. 先明确最终方案、接口变化与调用方边界；新增设计决策回写 spec.md。
2. 同步实现、公开注释、消费示例和测试；生成物只从源码生成。
3. 围绕该职责的默认、显式配置、状态变化、异常与生命周期做真实验证；按适用范围执行双 SDK、Golden、设备或交付检查。
4. 结果绑定候选、环境和必要证据，更新 acceptance.md；真实剩余工作只在 tasks.md 维护。

本次文档整理不执行上述实现或候选验收，不据旧命令流水推定当前检查通过。

## 默认文字布局实现安排

头像外尺寸继续由 size/Theme/Token 决定，不随文字长度或系统字号默认增长。默认直接 Text/TText 在圆角安全区域内单行省略；无法保留原文字形时使用现有 TIcons.ellipsis 居中图标，仍可保留前缀时使用原生末尾省略号。完整原文或显式 semanticsLabel、semanticsIdentifier 和方向保留给无障碍语义。可见标签将手动换行合并为空格。

通过已有组件回归入口独立运行受影响套件与覆盖率检查，保持 95% 门槛。功能检查通过后，在 Linux Flutter 3.32.0 比对既有 Golden，仅更新已确认的预期视觉变化并用同一环境复跑。无新增公开 API。
