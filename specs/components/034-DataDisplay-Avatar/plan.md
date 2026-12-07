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

实际执行和结果以 acceptance.md 绑定的源码及环境证据为准，不据旧命令流水推定新候选通过。

## 当前本地固定尺寸文字候选

头像外尺寸按现有 size/Theme/Token 解析，不再按文字增长。仅对默认直接 Text/TText 使用圆角安全区域、原生字体行高、单行 ellipsis；文字高度不足时用 FittedBox.scaleDown 适配。原生省略不能留下原文字形时使用现有 TIcons.ellipsis 图标居中表示，保留完整无障碍标签；仍有文字前缀时继续使用原生末尾省略号。手动换行的可见文案合并为空格；显式段落控制及自定义内容保留调用方所有权。

组件构造参数不变，公共 Text/TText 不修改。验收检查固定外尺寸、列表及头像组布局、可见字形和完整语义，记录缩放输入和实际绘制大小，不能把输入 3 倍等同于完整绘制 3 倍。跨 SDK、真机、模拟器与 Golden 的结果分开记录。

圆角安全区域按实际行框高度计算横向截面，保留原纵向适配上限；不再把所有文字限制到固定内接正方形。小数宽度回归与 iOS PingFang SC 实测共同验证1倍双字完整显示、字体和外尺寸不变。
