## API

### TNavBar

#### 构造方法

##### TNavBar

| 名称 | 类型 | 默认值 | 说明 | 必传 |
| --- | --- | --- | --- | --- |
| actions | List&lt;TNavBarItem&gt;? | - | 右侧操作项（对齐 AppBar.actions） | 否 |
| belowTitleWidget | Widget? | - | NavBar 标题区域下方的 Widget。 该内容位于 `height` 所定义的内容高度内；内容较高时，调用方需要同步增大 `height`，避免挤压标题栏。 | 否 |
| centerTitle | bool | true | 标题是否居中 | 否 |
| flexibleSpace | Widget? | - | 固定背景 Widget。 位于导航栏内容下层；若 Theme 的背景色完全不透明，背景内容不会透出。 | 否 |
| height | double | 48 | 导航栏内容高度，默认 48，同时作为 preferredSize 的高度来源。 不随系统字号自动增长；文字较大时可通过该参数预留空间。 | 否 |
| key | Key? | - | 组件标识，用于区分或保留组件状态。 | 否 |
| leading | List&lt;TNavBarItem&gt;? | - | 左侧操作项（对齐 AppBar.leading） | 否 |
| onBack | VoidCallback? | - | 默认返回按钮的点击事件。 仅在 `useDefaultBack` 为 true 时生效。提供该回调时，由调用方完全接管返回 行为；未提供时，默认返回按钮会执行 `Navigator.maybePop`。 | 否 |
| title | Widget? | - | 标题控件。 文本标题可传入 `Text('标题')` 或 `TText('标题')`。 默认使用 NavBar 的标题字体和标题颜色，单行显示，横向超出时省略。 与 Flutter AppBar 一致，标题子树的继承字号最多放大至 1.34 倍，导航栏不自动增高。 标题自身的 textScaler 或内部 MediaQuery 可覆盖限制；需要时用已有 height 预留空间。 显式字体度量、段落配置及复合标题保留调用方控制。 标题自身的显式文本样式优先；仅设置部分字段时，其余字段使用标题默认值。 复合标题内部可通过更近的 TTextThemeData 区分主副标题样式。 外层通用 TTextThemeData 的同名字段由本槽默认覆盖；需保持旧外观时显式指定。 | 否 |
| useBorderStyle | bool | false | 是否使用边框模式 | 否 |
| useDefaultBack | bool | false | 是否使用默认的返回按钮，默认不显示 | 否 |
| useSafeArea | bool | false | 是否避让顶部系统安全区。 默认为 false。仅当导航栏直接位于页面顶部且外层未处理安全区时开启。 开启后，安全区高度只计入实际渲染高度，不计入 `preferredSize`； `height` 始终表示导航栏内容高度。 | 否 |


### TNavBarItem

NavBar 操作项

#### 构造方法

##### TNavBarItem

| 名称 | 类型 | 默认值 | 说明 | 必传 |
| --- | --- | --- | --- | --- |
| customWidget | Widget? | - | 自定义组件，优先级高于 icon，可以是任意 Widget | 否 |
| icon | IconData? | - | 图标 | 否 |
| iconColor | Color? | - | 图标颜色 | 否 |
| iconSize | double? | 24.0 | 图标尺寸，默认 24；显式传入 null 时由当前 `IconTheme` 决定。 | 否 |
| onTap | VoidCallback? | - | 点击回调；`null` 表示禁用 | 否 |
| padding | EdgeInsetsGeometry? | - | 内部填充 | 否 |


### TNavBarBorder

NavBar 边框配置（迁入 ThemeData）

#### 构造方法

##### TNavBarBorder

| 名称 | 类型 | 默认值 | 说明 | 必传 |
| --- | --- | --- | --- | --- |
| color | Color? | - | 边框颜色 | 否 |
| padding | EdgeInsetsGeometry? | - | 内部填充 | 否 |
| radius | double | 22.0 | 边框圆角 | 否 |
| width | double | 1.0 | 边框宽度 | 否 |


### TNavBarThemeData

NavBar 组件 ThemeExtension

管理 TNavBar 的子树级默认样式（标题颜色、背景、内边距、阴影、边框等）。
构造器参数优先级高于 ThemeData。高度属于 PreferredSizeWidget 契约，只能通过 TNavBar.height 设置。

复制配置时，省略或传入 null 会保留原值；恢复下层 Theme 或 Token 时，
重新构造主题并只传入仍需保留的字段。

<!-- api-theme: fields -->

#### 配置项


| 名称 | 类型 | 默认值 | 说明 | 必传 |
| --- | --- | --- | --- | --- |
| backgroundColor | Color? | - | 背景颜色 | 否 |
| backIconColor | Color? | - | 返回图标颜色 | 否 |
| border | TNavBarBorder? | - | 操作项边框配置，仅在 TNavBar.useBorderStyle 为 true 时生效 | 否 |
| boxShadow | List&lt;BoxShadow&gt;? | - | 底部阴影 | 否 |
| opacity | double? | - | 背景颜色透明度，未配置时为 1 | 否 |
| padding | EdgeInsetsGeometry? | - | 内部填充 | 否 |
| titleColor | Color? | - | 标题的子树默认颜色。 仅在 NavBar 标题未自行提供前景色时生效；标题 Widget 自身的显式颜色优先。 | 否 |
| titleMargin | double? | - | 中间文案左右两边间距 | 否 |
