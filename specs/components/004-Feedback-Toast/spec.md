# Toast 设计说明

<a id="record-004-contract-alignment"></a>
<a id="record-006-overlay-config-and-placement"></a>
<a id="record-054-overlay-pointer"></a>

## 背景与目标

以下保留设计形成时的问题与依据；已修复的问题不表示当前代码仍有同一缺陷。

旧时长哨兵、位置算法和遮罩参数使加载提示与背景交互难以一致解释。

TDesign Flutter 的 TToast 组件在与 TDesign Mobile 对齐时存在两处默认行为偏差，且遗留一处魔法数字哨兵值的风险：

1. **默认背景色过深**：默认背景使用 `fontGyColor1`（`#E5000000`，rgba(0,0,0,0.9)，白色页面约 #1A1A1A），比 TDesign Mobile 的 `--td-toast-bg-color: @font-gray-2`（rgba(0,0,0,0.6)，白色页面约 #666666）更黑、更不透明。
2. **默认消失时长偏长**：普通 toast 默认 `duration = 3000ms`，而 TDesign Mobile 的默认时长为 2000ms。
3. **魔法数字哨兵值**：原实现用 `Duration(seconds: 99999999)` 作为"永不自动消失"的哨兵标记。若用户恰好传入相近的超长 duration，会被误判为无限、toast 永不消失。

- 各 show 方法（showText / showIconText / showSuccess / showWarning / showFail / showLoading / showLoadingWithoutText）构建气泡时，背景色取值 `toastTheme.backgroundColor ?? theme.fontGyColor2`。
- 未通过 `TToastThemeData(backgroundColor:)` 自定义时，默认背景为 `fontGyColor2`（rgba(0,0,0,0.6)）。
- `toastTheme.backgroundColor` 优先级高于默认 token，自定义覆盖行为保持不变。

在 Issue #50 的调研（见 `t_toast.dart` 现状与小程序 `tdesign.tencent.com/miniprogram/components/toast` 对比）中，当前 Flutter `TToast` 与小程序 Toast 存在以下核心差距：

1. **无可见遮罩（showOverlay）**：现有实现只有"透明 `preventTap` 拦点击层"（`Colors.transparent`），没有小程序 `showOverlay` 提供的**可见半透明蒙层**能力，导致 cover demo 无法实现。
2. **遮罩属性无收敛口**：现有 `preventTap` 是散落在 6 个 `showXxx` 上的 `bool?`，没有统一的"蒙层行为"配置；小程序侧 `overlayProps`（遮罩颜色、透明度、是否拦点击、zIndex 等）无从透传。
3. **无 placement（top/middle/bottom）**：小程序 Toast 支持 `placement: top / middle / bottom` 三种位置，Flutter 侧固定 `Center` 居中，无法顶部/底部展示。

## 范围与非目标

本组件的内容、状态、布局与生命周期按最终方案维护；跨组件 Token/Material 规则引用 Theme 工程 Spec，公开 Demo 与 Golden 范围引用对应工程规范，不把已取代的阶段限制继续作为当前要求。

## 最终方案与行为契约

### 展示与生命周期

- 所有 show 方法默认 duration 为 2000ms，包括加载提示。正时长自动关闭，零或负时长持续展示到主动 dismiss；不再公开 infiniteDuration。
- 匿名 Toast 共用内部标识，后一次替换前一次；同 ID 替换，不同 ID 可并存。关闭和替换清理计时器及 Overlay，避免叠加变暗和重复移除。
- TToastThemeData.backgroundColor 显式值优先，否则回退 fontGyColor2；默认外观随 TDesign 主题变化。

### 遮罩与位置

- TOverlayConfig.showOverlay 只控制可见遮罩；preventScrollThrough 只控制背景点击、触控拖动和鼠标滚轮，二者四种组合均有效。自定义 Toast 内容自身仍可交互，关闭后恢复背景行为。
- color 显式时使用其颜色；否则由 opacity 派生黑色遮罩。Toast 的 opacity 与 Popup 的蒙层配置不是同一个公开契约。
- Toast 默认中心按真实 Overlay 高度定位：top 25%、middle 45%、bottom 75%，水平居中。首选位置使气泡越出 Overlay 时，仅沿纵向移回边界内；正常空间的位置保持不变。以实际渲染坐标验收，不以 Align 枚举或布局参数代替。

### 图文 Toast 换行

- `showIconText`、`showSuccess`、`showWarning` 和 `showFail` 共用图文布局。横向和纵向文案默认最多一行，显式传入 `maxLines > 1` 时按配置换行，超出指定行数时显示省略号。
- 显式多行场景下，手动换行计入行数上限。最后一行因手动换行而隐藏后续内容时，同样在行尾显示省略号。
- 横向和纵向默认最大宽度分别为 185 和 136 逻辑像素，局部主题仍可覆盖宽度上限。
- 显式多行的横向气泡高度随内容和字号增长，由 Overlay 的可用高度约束，避免固定高度裁切行数上限内的文案。能容纳于 Overlay 的气泡在矮屏和大字号下仍须完整位于边界内；内容自身超过可用高度时仍受父约束限制，不承诺任意行数与字号同时完整显示。

## 关键决策与取舍

| 决策 | 理由与取舍 |
| --- | --- |
| 采用的方案 | 全部入口使用同一时长规则，零或负时长表示持续展示；取消特殊无限常量，减少两套生命周期语义。 |
| 保留的边界与代价 | 遮罩可见性与背景交互独立；同 ID 替换避免叠加变暗，不同 ID 仍可并存。 |

### 被取代的方案与原因

曾使用公开 infiniteDuration 哨兵并为加载默认无限展示；最终采用所有入口同一时长规则，以零或负时长显式表达持续显示，减少特殊常量与入口差异。

- `Colors.black.withValues(alpha:)` 需 Flutter 3.27+；项目基线 3.32.0 满足，latest 满足。
- 早期方案按剩余空间百分比定位，并曾将 middle 定为 50%；最终按 Overlay 全高中的实际内容中心定位，top/middle/bottom 为 25%/45%/75%。百分比定位不保证自动避让安全区。
- 最终遮罩参数为 `TOverlayConfig.preventScrollThrough`，替代 `preventTap`，同时控制背景点击和滚动；并非改成仅提供 `overlay` 就完成迁移。

## 兼容性与迁移

- 旧 infiniteDuration 迁移为 duration: Duration.zero；加载默认从长期展示改为 2000ms，需要长期加载时显式传零时长。
- preventTap 迁移为 preventScrollThrough；默认 middle 从 50% 调整为 45%。这些属于可感知行为变化，不能以整理文档重新声明为兼容。

## 自定义文案默认值

showText / showLoading 的 customWidget 文案槽整个子树接入与各自内置文案相同的默认字体和反色文字，使用相同主题/实例配置解析。Row、Padding、Builder 不切断传递；显式字段及内容内部更近的 TTextThemeData 优先，全局隔离保持。自定义内容仍自行布局，不强加内置文案的一行/三行限制；不更改其他 Toast 类型或图标。

属于默认行为变更：未配置或仅部分配置的自定义文字可能改变字体、颜色、字距、换行和尺寸。自带背景仍需调用方保证对比度；不新增配置。

## 验收标准

- 全部 show 方法验证 2000ms 默认值、正/零/负时长及显式关闭；加载提示同样遵循该规则。
- 分别验证 showOverlay 与 preventScrollThrough 四种组合、真实背景点击/拖动/滚轮和内容自身交互。
- 按真实 Overlay 坐标验证定位：气泡在首选位置不越界时，中心保持 top=25%、middle=45%、bottom=75%；首选位置使气泡越界时，仅调整纵向偏移，使可容纳的气泡完整位于 Overlay 边界内，并保持水平居中。内容自身超过可用高度时仍受父约束限制。
- 验证匿名与显式 ID 的替换、并存和清理，确认无重复移除或半透明叠加。

验收标准描述应满足的行为，不表示已执行或通过；执行范围与证据见 [acceptance.md](./acceptance.md)，剩余事项只在 [tasks.md](./tasks.md) 维护。

跨组件配置职责见 [Theme 契约](../../engineering/048-Theme-configuration-contracts/spec.md)，视觉方法见 [Golden 规范](../../engineering/044-Testing-golden-regression/spec.md)。

发布归类：本轮与 Button/NavBar 的默认文字槽调整采用同一 patch 策略。未配置、空样式或部分显式样式仍可能改变字体、颜色、换行、尺寸和省略位置；原生 Text 的字体也可能受新默认值影响，段落参数沿用既有语义。保留旧外观需在实例或内容内部主题中明确所需字段；不以参数签名不变或测试通过承诺零兼容风险。


## 1.0.1 overlay-lifecycle

所属 Overlay 卸载（含首次绘制前）清理实例、自动关闭与延迟销毁任务，旧 Entry 延迟回调不能删除同 ID 新实例；保持匿名替换、显式 ID 并存及持续时间默认值。


### Review 边界补全

遮挡后卸载也必须释放：以独立、零尺寸、无交互且 maintainState=true 的生命周期哨兵跟踪所属 Overlay，而非把内容 Entry 的 mounted 当作 owner 生命周期。Toast 内容不设置 maintainState，保留原有遮挡/重建及计时语义；清理时同时移除哨兵与内容，取消所有计时任务。首次绘制前卸载仍由 post-frame 检查兜底。Entry 卸载通知时祖先可能尚未结束 unmount，必须在微任务中复核 Overlay.mounted 后再清理，不能在通知时同步判定。

### 后续默认行数计划

计划从 1.2.0 起将图文 Toast 默认最大行数由 1 行调整为 3 行；布局、字号缩放与迁移评审在该 minor 交付前完成。本 patch 默认仍为 1 行，不新增 API。需保持单行的应用可提前显式设置 `maxLines: 1`。

<a id="record-1286-max-width"></a>

## 实例最大宽度（#1286）

- `TToast.showText` / `showIconText` / `showSuccess` / `showWarning` / `showFail` / `showLoading` / `showLoadingWithoutText` 新增可选参数 `double? maxWidth`。
- 宽度优先级：实例参数 `maxWidth` > `TToastThemeData.maxWidth` > 原有内置回退宽度；不传时行为不变。
- 已有 `constraints`、位置、行数、时长、遮罩等参数语义保持不变。
- 验收：实例 `maxWidth` 可覆盖默认与主题配置的宽度，消息内容按新宽度换行且不超出约束。
