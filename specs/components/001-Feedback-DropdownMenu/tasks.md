# DropdownMenu 未完成事项

<a id="record-001-anchored-overlay"></a>
<a id="record-011-official-demos"></a>

## 设备与视觉

- [ ] 在目标设备上完成窄屏、键盘和视觉动画人工验收。
- [ ] 独立验证非仿射 Impeller shader 路径，不从仿射测试或 Linux Golden 推断通过。
- [ ] 窄屏下上下展开方向符合预期。
- [ ] 键盘弹出时面板不遮挡输入区域、不越过安全区。
- [ ] root Overlay 和嵌套 Overlay 下触发栏、面板、遮罩保持锚定。
- [ ] 快速点击多个菜单项时无空白闪烁或旧面板残留。
- [ ] 系统 reduced-motion 开启后无明显动画。

## 最终候选与交付

- [ ] 实际交付前，将适用验收标准绑定最终候选 SHA、SDK 与环境；共享状态隔离的局部结果不能替代其余设备和视觉验收。
- [ ] 核对 #1195 / #1203 历史本地追加补丁是否进入实际交付候选，并基于最终 head 复核 CI 与 Review；不把本地结果当作远端通过或已进入某个版本。
- [ ] 合入过程改变生产源码、测试或依赖时，重跑受影响门禁并更新候选指纹。

历史已完成步骤由 [验收记录](acceptance.md) 和 [Controller 联合证据](evidence/controller-validation.md) 追溯；整理不关闭以上事项，也不依据旧远端状态推断当前状态。
