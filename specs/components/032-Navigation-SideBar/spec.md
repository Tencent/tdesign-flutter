# SideBar 设计说明

## 背景与目标

以下保留设计形成时的问题与依据；已修复的问题不表示当前代码仍有同一缺陷。

选中状态与文字样式重叠会使选中、禁用和普通颜色相互覆盖。

Flutter SideBar 的公开 Demo、结构状态所有权和默认宽度与新版 Figma、小程序 develop 不一致。当前 Theme 同时持有 `style`、`height`，Demo 使用 106/116dp、20 个数字条目和额外公开入口，无法逐屏验收。

## 范围与非目标

选中前景统一由 selectedTextStyle.color 决定，图标和指示线使用同一状态色。

## 最终方案与行为契约

- `TSideBar` 继续是受控组件：`value` 由调用方持有，点击可用项仅通过 `onChanged` 报告值。
- `variant` 为非空实例结构状态，枚举值为 `line`、`tag`，默认 `line`。
- `width` 为非空实例布局参数，默认 103dp；`height` 保持可空实例参数，空值占满当前屏幕高度。
- `TSideBarThemeData` 只持有可继承的颜色、文字和间距视觉值，不持有 `style`、`width`、`height`。
- `TSideBarItem` 是不可变数据配置，不是 Widget，不接收 `key`；真实 Widget `TSideBar` 与内部渲染项保留 Flutter Key。
- 每项提供可访问的 label、selected、enabled 语义；disabled 项不触发回调。
- 默认标签使用 Body Large Token，图标 20dp，选中指示线 3×14dp，line/tag 圆角 9dp。
- 默认选中标签使用 600 字重；Badge 以标签文字自身的右上角为锚点，不以整行剩余宽度为锚点。
- `TSideBarItem.badge` 接收 `TBadgeConfig`，仅配置徽标内容、样式和可选位置；标签
  文字由 SideBar 作为锚点注入。`TBadgeConfig.offset` 只用于逐项显式微调。

### 选中项滚动

- 调用方改变 `value` 后，列表在用户未控制视口时定位到最新有效选中项。滚动过程中同时更新选中项和列表时，旧请求退出，不能继续将视口推向旧列表里的目标。
- 新请求只能显式取消由当前 SideBar 发起且仍在运行的旧定位动画。触摸按住、拖动或用户滚动期间，`value` 仍更新选中状态，由用户控制视口。手势结束后不补做本次跳转。
- 父组件用相同选中值和相同内容重建时，正在进行的定位继续完成，列表实例是否相同不影响这一行为。

### Demo 契约

- 公开入口保留小程序可操作的锚点、切页、带图标、自定义样式四项。
- 详情优先按新版 Figma 使用 10 项“选项”占位数据，默认选中第二项；第二项圆点 Badge，第三项数字 Badge 8。
- 锚点与切页内容按新版 Figma 使用“标题”及 48dp 圆角方图纵向列表，行高 80dp。
- 切页第五项禁用；自定义样式使用 `tag` 结构。
- 锚点模式快速连续选择时采用最后一次请求生效；旧滚动任务结束或取消后不得用中间视口覆盖最新选中值。
- 小程序的 5 项、第四项数字 Badge 及 64dp 圆图三列宫格与新版 Figma 差异较大，记录但不覆盖 Figma 优先的公开视觉；交互仍参考小程序的受控切换、锚点同步和禁用模式。
- 不在公开 Demo 混入 loading、未选中颜色或旧“非通栏”入口；这些能力由自动化测试覆盖。

### Theme 优先级

实例视觉参数 > `TSideBarThemeData` > TDesign 语义 Token。结构状态只由实例参数持有。

选中文字样式按 `TextStyle.merge` 合并 Theme 与实例；颜色按字段解析：实例 `selectedTextStyle.color` > 实例 `selectedColor` > Theme `selectedTextStyle.color` > Theme `selectedColor` > 品牌色 Token。文字、图标和指示线使用相同的选中颜色；只设置字号不能清空颜色。默认指示线保持 3×14dp，不读取 M3 自动生成的配色。

ThemeExtension 的 nullable 视觉字段以 `null` 表示继续使用实例配置、组件结构默认值或当前 TDesign token。主题插值只有在两端都有显式值时执行连续插值；任一端为 `null` 时在 50% 切换点离散保留对应回退，不能把 `null` 当作透明色、零内边距或空文字样式。两侧均为 `null` 时结果保持 `null`。

## 关键决策与取舍

| 决策 | 理由与取舍 |
| --- | --- |
| 采用的方案 | 选中前景统一由 selectedTextStyle.color 决定，图标和指示线使用同一状态色。 |
| 保留的边界与代价 | 项只携带内容和身份，不复制同义 textStyle；保留主题的排版继承但隔离状态颜色。 |

### 设计演变中的关键理由

- 根因：多个 `handleSidebarChange` 并发复用 `_isProgrammaticScroll`；旧动画结束或取消时会提前恢复视口同步，并以中间位置覆盖最后一次选择。
- 修复：为程序化滚动增加递增任务序号，只有最新任务可以结束程序化滚动态并根据最终视口校准，旧任务完成后不再回写。
- 回归：新增 `2 → 5 → 3`、每次间隔 80ms 的连续选择测试。修复前稳定得到 `Expected: 3 / Actual: 1`；修复后动画中及结束后均保持 3，并对齐第三项标题。
- 列表缩短时，仅使旧请求失效无法停止它已发出的动画。按「正在滚动」统一取消又会中断手势，因此同时维护请求序号和动画归属，分别约束后续迭代和当前活动。

## 兼容性与迁移

- 移除 `TSideBarItem` 构造器中从未保存或使用的 `key` 参数；调用方删除 `key:` 即可，不改变 `value` 的选中语义或默认样式。
- `TSideBarVariant.normal` 改为 `line`，`outline` 改为 `tag`。
- `TSideBar.style` 重命名为非空的 `variant`，默认 `line`。
- `TSideBarThemeData.style`、`height` 被移除。
- `TSideBar` 默认宽度从依赖父约束/最小 106dp 收敛为固定 103dp，并新增 `width` 覆盖入口。
- 带 `child` 的 `TSideBarItem.badge` 不再被静默覆盖；debug 模式会断言失败，调用方
  删除 `child`，标签锚点由 SideBar 提供。

## 验收标准

- 默认、显式配置、关键状态与边界行为符合最终方案；功能、视觉和人工路径按适用范围分别验收。
- 自动滚向远端项时缩短列表并改变选中值，滚动结束后最新有效选中项可见。同值同内容重建后，原定位目标仍能进入视口。
- 拖动期间外部选中可见或屏外项时，手指继续控制列表。触摸接管自动滚动时，旧请求不再发起定位。

验收标准描述应满足的行为，不表示已执行或通过；执行范围与证据见 [acceptance.md](./acceptance.md)，剩余事项只在 [tasks.md](./tasks.md) 维护。

跨组件配置职责见 [Theme 契约](../../engineering/048-Theme-configuration-contracts/spec.md)，视觉方法见 [Golden 规范](../../engineering/044-Testing-golden-regression/spec.md)。
