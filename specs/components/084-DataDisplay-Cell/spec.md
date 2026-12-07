# Cell 设计说明

## 背景与范围

本节记录 PR #1162 的 `TCellGroup.scrollable` 高度约束修复。原实现同时使用 `Expanded` 和普通 `ListView`，在父级高度无界时触发布局异常。修复需要允许外层滚动容器承载列表，同时保留默认非滚动模式的布局路径。

范围仅限 CellGroup 的高度适配和滚动归属；不扩展 Cell 内容的固有尺寸支持，不调整公开参数、默认值、主题及内容生命周期。跨组件主题职责见 [Theme 契约](../../engineering/048-Theme-configuration-contracts/spec.md)。

## 行为契约

`scrollable` 默认仍为 `false`。有界表示父级约束的最大高度有限，不要求父级提供紧约束；`Column` 或 `SingleChildScrollView` 是否有界以实际传入的约束为准。

| 配置与约束 | 布局 | 滚动归属 |
| --- | --- | --- |
| `scrollable: false` | 保留按内容布局的 Column，不引入 LayoutBuilder 或 ListView | 由调用方决定 |
| `scrollable: true`，高度有界 | 组撑满可用高度，标题后剩余空间分配给列表 | 内部 ListView |
| `scrollable: true`，高度无界 | 列表 shrinkWrap，组按内容高度布局，不使用 Expanded | 内部禁止用户滚动；有外层滚动容器时由外层处理 |

无界 Column 本身不提供滚动能力；内容超过屏幕时，调用方仍需提供滚动容器或为组设置有限高度。标题、builder、分隔线、卡片圆角和主题解析保持原职责。

## 决策与限制

- 仅滚动模式需要读取父级高度，故仅该路径使用 LayoutBuilder；共用内容构建逻辑，避免复制两套标题与主题布局。
- 未采用无条件包裹 LayoutBuilder 的初始方案：它会使原本可计算固有尺寸的空组和自定义 builder 组合抛异常，影响与修复目标无关的默认路径。
- 非滚动路径不额外阻断固有尺寸计算，不等于承诺任意内容均支持 IntrinsicHeight/IntrinsicWidth。普通 TCell 内部也可能依赖布局约束，能否计算仍取决于实际子树。
- 无界模式的 shrinkWrap 需要测量内容，长列表可能增加布局成本；大量数据应优先提供有限高度并使用内部滚动。本次不新增虚拟列表 API 或公共布局封装。

## 兼容性

不改变 API 签名或默认值；保留原有可用的有界滚动与非滚动模式，修复原先报错的无界滚动组合。需要内部滚动时，调用方应提供有限高度（如 SizedBox，或在有界 Flex 中使用 Expanded）。

## 验收标准

- 有界滚动组可通过实际拖动改变内部滚动位置，标题保持在列表外。
- 无界滚动组在 SingleChildScrollView 和普通 Column 中无约束异常；拖动外层滚动容器内的 cells 时，外层偏移增加、内层偏移不变。
- 默认非滚动组的空组及可计算固有尺寸的自定义 builder 在 IntrinsicHeight 中正常布局。
- 原有 Cell 测试保持通过，双版本严格分析与组件生产覆盖率满足仓库门禁。

实际结果见 [acceptance.md](./acceptance.md)，未覆盖事项见 [tasks.md](./tasks.md)。

## 卡片圆角与描边

[Issue #1240](https://github.com/Tencent/tdesign-flutter/issues/1240) 报告卡片圆角不可见。旧实现对组容器裁切，默认左右各 16 逻辑像素的 `cardPadding` 使单元格底色与外层圆角错开，所以设置了 `cardBorderRadius` 后仍可能看到直角。

### 行为契约

| 形态与配置 | 可见效果 |
| --- | --- |
| 卡片，`groupBordered` 未配置或为 `false` | 单元格列表按卡片半径裁切，显示底色圆角 |
| 卡片，`groupBordered: true` | 描边沿同一圆角轮廓绘制在单元格上方，留白位于描边外 |
| 普通组，`groupBordered: true` | 边框沿组容器边缘绘制 |

显式 `cardBorderRadius` 优先，缺省时使用 `radiusLarge`。单元格负责绘制自身底色和按压色。卡片沿用 `cardPadding`，开启描边时仍保留原布局计入的描边宽度。

### Patch 范围与兼容性

本次按已有卡片样式修复纳入当前 patch。现有调用继续通过 `cardBorderRadius` 设置圆角，通过 `groupBordered` 控制描边。开启卡片描边的用户会看到边框从组边缘移至单元格底色边缘，单元格尺寸及位置沿用原有布局。

组外框方案能显出单元格的圆角，但侧边留白仍会把外框与底色隔开。本次让裁切与描边共用同一轮廓，使边框贴合卡片底色。

### 验收标准

- 默认、零和自定义 `cardPadding` 下，裁切范围贴合单元格列表并使用解析后的卡片半径。
- 关闭描边时可见底色圆角。开启时描边与裁切边界重合，四角连续。
- 同一配置下，修复前后单元格尺寸和位置一致。普通组边框仍沿组边缘绘制。

当前候选的结果见 [卡片描边验收](./acceptance.md#2026-12-03-卡片描边贴合白底)。
