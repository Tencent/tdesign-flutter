# NavBar 设计说明

## 背景与目标

以下保留设计形成时的问题与依据；已修复的问题不表示当前代码仍有同一缺陷。

导航栏状态、动作和视觉默认混合会让组件与页面职责不清。

NavBar 需要同时对照新版 Figma 的 H5/Flutter 专属移动画板、小程序公开 Demo 与 Flutter 的 `PreferredSizeWidget` 约束。现状默认显示返回箭头，与小程序 `leftArrow = false` 和 Figma 的无返回基础状态冲突；标题回退仍使用 Body Token；`useBorderStyle` 同时存在于实例与 Theme，形成结构状态的双状态源；公开 Demo 与新版 Figma 的 H5/Flutter 示例顺序和图片尺寸也未完全一致。

- Figma 主基准：分支 `4SdclZkcv5bPgX6pa8AsmI`，NavBar 页面节点 `24386:5240`。H5/Flutter 与小程序分别提供 `375 × 1318` 画板，不能互相机械复制。
- 小程序参考：`develop` 分支 `packages/components/navbar/_example/` 与 `navbar.less`。默认不显示返回、内容高度 48、返回图标 24、标题使用 Title Large；搜索宽 252、图片为 `87 × 24`。
- Flutter 设计模式：组件是 `PreferredSizeWidget`，页面导航与安全区由父级 Scaffold / 路由共同拥有；小程序的 `fixed`、`placeholder`、`delta`、宿主胶囊和顶部系统偏移不移植为 Flutter API。

## 范围与非目标

### 目标

- 公开 Demo 对齐 Figma 的 H5/Flutter 画板，并保持小程序的内容顺序、尺寸 Token 与真实操作反馈。
- 收敛默认返回、内容高度、标题字体、返回图标与边框结构状态。
- 明确实例、Theme、Material Theme 和 TDesign Token 的所有权与优先级。
- 建立组件、Demo、light/dark Golden、双 SDK 与 Android 真机回归证据。

### 涉及

- `TNavBar`、`TNavBarThemeData`、NavBar Example、生成 API / 示例片段。
- NavBar 组件测试、Demo 测试、组件与页面 light/dark Golden、共享导航视觉矩阵。
- Android 真机集成操作与普通 APK 持久安装验收。

### 不涉及

- 不在 Flutter 中伪造微信右上角系统胶囊、iOS 状态栏或 Home Indicator。
- 不复制小程序 `fixed`、`placeholder`、`safeAreaInsetTop`、`delta`、`visible`、`zIndex` API。
- 不删除 Flutter 已有的 Widget 组合、`PreferredSizeWidget`、`belowTitleWidget`、`flexibleSpace` 和安全区能力。

- 其他导航组件的公开契约。
- 小程序宿主系统胶囊的绘制与交互。

## 最终方案与行为契约

### 实例状态

- `useDefaultBack` 默认 `false`；只有显式开启时才渲染默认返回按钮。
- `height` 为非空 `double`，默认 48，同时作为 `preferredSize.height` 和内容高度的唯一来源。
- `useBorderStyle` 为非空实例结构状态，默认 `false`；Theme 不保存该布尔选择器。
- `centerTitle`、`leading`、`actions`、`title` 与 `belowTitleWidget` 继续由当前实例拥有。
- 标题入口收敛为与 `AppBar.title` 一致的单一 `Widget? title`；文本标题使用 `Text`，不再同时暴露 `String? title` 与 `Widget? titleWidget`。
- 默认返回图标为 24；未提供 `onBack` 时执行 `Navigator.maybePop`。提供 `onBack` 时由调用方完全接管返回行为，可自行决定是否 pop。
- `TNavBar` 不持有可变状态，使用 `StatelessWidget`；`TNavBarItem` 只描述操作项数据，具体 Widget 构建由 `TNavBar` 私有实现负责。

### Theme 与样式优先级

- 标题字体默认回退 TDesign Title Large（18/26/600），不再回退 Body Large。
- `titleColor`、`backIconColor`、`backgroundColor`、`padding`、`titleMargin`、`opacity`、`border`、`boxShadow`由TNavBarThemeData提供默认；Text/TText标题均接收已有标题字体与颜色，实例显式字段优先。
- 解析优先级为受支持的实例参数 > TNavBarThemeData > TDesign Token/内置默认；外部 AppBarTheme 不反向决定组件外观。
- `TNavBarBorder` 只定义边框的颜色、宽度、圆角与内边距，不决定是否启用边框模式。
- `TNavBarThemeData.copyWith` 保持 Flutter 常见的类型安全语义：只替换非空参数，
  省略或传入 `null` 均保留原值；需要清除配置时重新构造 ThemeData，只传入仍需保留的字段。
- Theme 动画对固定默认值（`titleMargin = 16`、`opacity = 1`）和两端显式配置的
  `padding`、边框、阴影做连续插值；依赖运行时 TDesign Theme 的 nullable
  颜色或间距在任一端未配置时离散切换，避免把 `null` 错当成透明色或零间距。

### Demo

- “组件类型”依次展示 Figma H5/Flutter 画板中的：基础 H5、左侧多操作、右侧多操作、搜索、图片。
- “组件样式”依次展示：标题居中、标题左对齐、普通标题 / 返回文字与 28/36 大标题、自定义颜色。
- 图片固定 `87 × 24`；搜索与图片示例保留 Figma H5/Flutter 画板中的右侧操作项。
- 点击关闭、首页、更多与返回均产生可见反馈；搜索框可真实输入。

<a id="source-082"></a>

### 082 · 标题文字默认值

仅title通过既有TTextStyleScope提供标题样式及单行省略默认，不扩展到leading/actions、belowTitleWidget或flexibleSpace。外层TD文字主题重复字段由标题默认覆盖，段落配置和未重复字段保留；内容内部更近的局部TD文字主题与实例显式样式仍优先。

默认TText不再保持正文外观，属于breaking默认行为变化；全局隔离不变，不新增开关。复合标题的副标题可显式设置字体或内部局部主题。共同规则及迁移见[082迁移说明](../009-Basic-Button/text-slot-migration.md)，原结果见[验收](./acceptance.md#source-082)。

## 关键决策与取舍

| 决策 | 理由与取舍 |
| --- | --- |
| 采用的方案 | 实例表达标题、动作和状态，内容区域使用 Widget 组合，主题只管理具体视觉。 |
| 保留的边界与代价 | 保留返回及安全区的 Flutter 行为，不机械增加平台模板能力。 |

### 设计演变中的关键理由

- 默认返回变化会影响未显式传参的页面，必须在更新日志标为 breaking 并给出迁移方式。
- 微信宿主胶囊不属于 Flutter 组件所有权；伪造会制造错误的平台承诺，因此只记录视觉差异。
- 页面 Golden 固定 Figma 视口，但系统状态栏不属于 Flutter `RepaintBoundary`，由真机截图补证。
- `copyWith(field: null)` 不再清空字段；需要清空时重新构造 ThemeData，以换取公开 API 的静态类型安全。

## 兼容性与迁移

- `useDefaultBack` 默认值由 `true` 改为 `false`，属于默认行为变化。
- `height` 从 `double?` 收敛为 `double`；显式传 `null` 的调用需要删除该参数。
- `useBorderStyle` 从 `bool?` 收敛为 `bool`，并从 `TNavBarThemeData` 移除；依赖 Theme 开启结构模式的调用需要迁移到实例。
- `title` 从 `String?` 改为 `Widget?`，并移除 `titleWidget`；文本调用迁移为 `title: Text('...')`，自定义标题直接迁移到 `title`。
- 提供 `onBack` 后不再自动执行 `Navigator.maybePop`；仍需自动返回的调用方应在回调中自行调用 pop，或不提供 `onBack`。
- 移除仅服务组件内部渲染的 `TBarItemAction` 与 `TNavBarItem.toWidget`；操作回调改用 Flutter 标准 `VoidCallback`。
- `TNavBarThemeData.copyWith` 参数由 `Object?` 收敛为实际字段类型；合法的颜色、间距、
  边框和阴影调用无需迁移。过去使用 `copyWith(field: null)` 清除字段的调用，需改为
  重新构造 `TNavBarThemeData`。

## 验收标准

- Demo 的结构、顺序、尺寸和操作与 Figma H5/Flutter 画板一致。
- Figma 与小程序的宿主胶囊、系统栏及示例差异已明确记录。
- 组件与 Demo 行为测试通过，生产源码行覆盖率不低于 95%。
- Flutter 3.32.0 Linux 的组件、Demo 和共享导航 light/dark 严格 Golden 通过并逐张人工核对。
- Flutter 3.32.0 与 latest 全量 analyze 0 error / 0 warning。
- 双版本完成必要构建。
- Android 16 真机在最终代码 Hot Restart 后完成滚动、按钮回调、搜索输入和明暗主题操作；普通 APK 持久安装可从 Launcher 启动。
- 独立 GitHub / CNB PR、Issue #1027 NavBar 条目与 CodeBuddy Review 全部闭环。

验收标准描述应满足的行为，不表示已执行或通过；执行范围与证据见 [acceptance.md](./acceptance.md)，剩余事项只在 [tasks.md](./tasks.md) 维护。

跨组件配置职责见 [Theme 契约](../../engineering/048-Theme-configuration-contracts/spec.md)，视觉方法见 [Golden 规范](../../engineering/044-Testing-golden-regression/spec.md)。

## 当前本地文字布局修复

遵循 Flutter 官方 AppBar 的标题策略：保留 const 构造、double height=48、preferredSize=height；仅标题子树的继承字号最多放大 1.34 倍，不默认增高。标题按自然行框垂直居中，在固定标题槽内裁剪；操作区和正文不受限缩影响；导航栏内容在自身边界内裁剪，避免自定义可见溢出侵入正文。显式 Text/TText.textScaler 或标题内部 MediaQuery 可覆盖限制，需要时通过已有 height 容纳。无新增 API，不依赖 ExamplePage。

公开构造参数与 HEAD 一致；不修改全局 Text、不新增组件 API。NavBar 标题默认限缩仍须评估兼容性；Avatar 现已收敛到固定尺寸、单行省略及高度不足时局部适配，详见 [Avatar 当前契约](../034-DataDisplay-Avatar/spec.md#当前本地固定尺寸文字修复候选)，不再默认自动增长。发布分类以实际发布基线为准，不因没有新增 API 就认定兼容。

被取代的方案：固定头像缩字不满足完整字号；adaptive 构造器违反 API 收敛要求；极大 preferredSize 会破坏现有包装，整体 OverflowBox 会覆盖正文；ExamplePage 页面壳不能代替组件独立修复。历史实验与截图保留在独立证据目录，不作为当前候选证明。
