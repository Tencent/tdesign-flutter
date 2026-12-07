# Button 未完成事项

<a id="record-009-contract-alignment"></a>
<a id="record-037-disabled-theme-alignment"></a>

## 原记录明确未关闭

- [ ] 实际 Demo 视觉复核通过

## 当前候选复核

- [ ] 实际交付前，将验收标准绑定最终候选与 SDK，核对受影响结果；历史文档整理不作为当前候选验收，设备范围需单独确认。

已完成的开发步骤和旧 PR 创建过程已清理。原记录的远端 CI/Review 或设备连接状态不作为当前事实；相关事项需以实际证据核对，不能随文档整理关闭。

<a id="source-082"></a>

082原独立分支的已完成范围见[验收](./acceptance.md#source-082)；原有未完成项保持。新候选需重新绑定源码与环境，不能用历史结果自动关闭。


## #1180 文字槽后续

- [ ] 检查最终推送 head 的双版本测试与完整视觉 CI；本地结果不替代远端结论。

## 先前跨组件文字布局候选（历史范围）

- [x] 无新增公开 API；保留原构造调用，全局 Text/TText 与 ExamplePage 不修改。
- [x] 当时验证了 Button 四规格、Search 基线及 Avatar 增长；Avatar 增长方案已被当前固定尺寸候选取代，旧结果不外推。
- [x] NavBar 固定高度、标题继承字号上限 1.34；显式字号覆盖、正文与操作区隔离验证。
- [x] Flutter 3.32.0 / 3.47.8 各 1,076 项相关回归及严格 analyze。
- [x] Android 真机与 iOS 18.2 模拟器各 630 条测量、107 张截图；系统字体、应用内 1/2/3 倍。
- [x] API 文档重新生成并 --check；组件生产覆盖率均达到 95%。
- [ ] Linux Flutter 3.32 Golden（本机环境不具备，未更新基线）。
- [ ] 实体 iPhone 验证。
- [ ] 发布前评估 NavBar 标题默认限缩和文字 Avatar 默认布局变化的兼容策略；本轮仅推送功能分支，尚未合并或发布。

Avatar 最新方案与待办以 [Avatar tasks](../034-DataDisplay-Avatar/tasks.md) 为准；原跨组件 1,076 项及设备结果仅绑定先前候选，不表示当前工作区整体已复验。

本次本地最终复核：Flutter 3.32.0 / 3.47.8 各 960 项四组件、共享文字及直接消费者回归通过，严格 analyze 均无诊断；证据绑定 [Avatar 最终整理验收](../034-DataDisplay-Avatar/acceptance.md#最终整理复核2026-12-08本地未提交)。
