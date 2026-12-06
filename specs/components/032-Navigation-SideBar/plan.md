# SideBar 实施方案

## 实现组织

选中前景统一由 selectedTextStyle.color 决定，图标和指示线使用同一状态色。

项只携带内容和身份，不复制同义 textStyle；保留主题的排版继承但隔离状态颜色。

选中项定位由同一个请求循环处理。请求序号限制重复定位，ScrollPosition 仅跟踪由组件启动的动画，并在用户控制视口时终止本次定位。回归用例放在现有 SideBar Widget Test 入口。

## 影响范围

| 范围 | 实际入口 | 维护要求 |
| --- | --- | --- |
| 生产实现 | [tdesign-component/lib/src/components/sidebar](../../../tdesign-component/lib/src/components/sidebar) | 按 spec.md 的最终方案维护配置、状态和布局 |
| 测试与消费者 | [tdesign-component/test/components/sidebar](../../../tdesign-component/test/components/sidebar) | 对默认、覆盖、重建和直接组合消费者补充真实断言 |

## 实施顺序与验证

1. 先明确最终方案、接口变化与调用方边界；新增设计决策回写 spec.md。
2. 同步实现、公开注释、消费示例和测试；生成物只从源码生成。
3. 围绕该职责的默认、显式配置、状态变化、异常与生命周期做真实验证；按适用范围执行双 SDK、Golden、设备或交付检查。
4. 结果绑定候选、环境和必要证据，更新 acceptance.md；真实剩余工作只在 tasks.md 维护。

实际检查结果见 [acceptance.md](./acceptance.md)。
