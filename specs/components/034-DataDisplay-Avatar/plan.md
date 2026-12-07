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

## 当前本地文字布局实现与验证

默认直接 Text/TText 保留完整系统字号，size 为最小边长，按原生文字包络及圆角/圆形几何增长。图片、图标、自定义 Widget 与显式主题 dimension 保持原控制权；固定父约束仍可能裁切，不自动缩字。头像组复用实际成员尺寸、方向、描边和层叠规则，宽度不足可横向滚动；列表在合理约束下随内容增长。内部主题尺寸识别放在未导出的 extension，不扩大公开类接口。

先验证注册的组件回归与公共接口消费方，再跑 Flutter 3.32.0/3.47.8 严格 analyze 和生产覆盖率。真实 Android 与 iOS 模拟器使用系统字体及应用内 1/2/3 倍缩放，核对行框、有效字号、正文位置、基线与组内滚动。Linux Golden 单独验收，不在 macOS 更新基线。
