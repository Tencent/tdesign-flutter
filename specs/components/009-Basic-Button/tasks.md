# Button 未完成事项

<a id="record-009-contract-alignment"></a>
<a id="record-037-disabled-theme-alignment"></a>

## 原记录明确未关闭

- [ ] 实际 Demo 视觉复核通过

## 验收入口

当前文字布局契约、已完成门禁与证据见 [acceptance.md](./acceptance.md)。历史设备、设计与发布待办仍按下列事项保留。

<a id="source-082"></a>
082原独立分支的已完成范围见[验收](./acceptance.md#source-082)；原有未完成项保持。新候选需重新绑定源码与环境，不能用历史结果自动关闭。

## #1180 文字槽后续

- [x] 文字布局基线的双版本测试与完整视觉 CI 已通过，候选和证据见 acceptance。

## 默认文字布局交付

- [x] 完成双版本独立组件回归与覆盖率登记；测试按组件归属维护，不用合并覆盖率替代独立门禁。
- [x] 逐图审查 Linux Flutter 3.32.0 Golden 并通过精确复跑；本轮结构整理保持原基线不变。
- [ ] 复核发布基线兼容性；不因没有新增 API 自动认定为 patch。
- [ ] 复核 #1233 原报告的 Flutter 版本和设备环境；当前结果不自动关闭该 issue。

验收结果见 [acceptance.md](./acceptance.md)。

## 多行居中回归

- [x] 补齐普通/渐变、四尺寸、Text/TText、1/2/3 倍、自动/手动换行和 start/center 对齐组合，验证段落中心、行内位置和完整高度。
- [x] 对照原实现，保留当前生产布局与 Golden，不新增 API。

具体环境与结果见 acceptance；本地测试不替代系统字体设备和发布验收。

## 品牌填充标签对比度（#1232）

- [x] 按填充色亮度选择主按钮 / danger 标签色，默认主题与 danger 行为不变。
- [x] 新增 `textColorOnBrand` 语义 Token 并接入 TThemeBuilder 的 `onPrimary`。
- [x] 补充单测覆盖默认亮/暗主题、黄色预设明暗两套与 Token 覆盖；本地 Flutter 3.32.0 复现验证通过。
