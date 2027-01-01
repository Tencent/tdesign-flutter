# DropdownMenu 实施方案

<a id="record-001-anchored-overlay"></a>
<a id="record-011-official-demos"></a>

## 实现职责

- 组件维护 OverlayEntry/Follower 锚定、placement 实测与滞后、动画切换及资源清理；Demo 只负责外部排列，不修补组件几何或默认视觉。
- value/values 与回调管理选中值，Controller 只承担单目标开关命令。复用 owner 与 operation epoch，区分共享状态写保护、异步业务回调/焦点保护和失去所有权后的本地浮层清理。
- 旧组件的 trigger、items 更新、post-frame 及动画恢复点核对 Controller 身份和 owner；失效请求仍完成 Future，不误清理新 owner，也不遗留旧 Overlay。
- 公开 Demo、dartdoc 与生成文档随实际契约更新；不将历史方案或阶段版本名作为新增 API 或发布日期承诺。

## 影响入口

| 范围 | 入口 |
| --- | --- |
| 生产实现 | [dropdown_menu](../../../tdesign-component/lib/src/components/dropdown_menu) |
| 组件回归 | [组件测试](../../../tdesign-component/test/components/dropdown_menu) |
| Demo 与消费回归 | [示例测试](../../../tdesign-component/example/test/dropdown_menu) |
| 五组件历史联合证据 | [Controller 验收](evidence/controller-validation.md) |

## 验证安排

按实际变更先运行 manifest 登记的聚焦功能回归、独立生产覆盖率与严格分析；双 SDK 分别解析依赖，不能合并覆盖率替代门禁。既有窄屏、键盘、Overlay、快速切换、减少动画及非仿射 shader 的设备待办继续保留。

只有绘制或布局实质改变时才在 Linux Flutter 3.32.0 检查相应 Golden；纯 Controller 逻辑或文档整理不修改基线。调度器/字体清单自测不等同于视觉通过。新增或变化的行为先更新 spec.md，执行结果绑定候选、SDK、指纹及未覆盖范围，集中写入 acceptance.md；待办只由 tasks.md 维护。

## 证据整理

一个组件保留一套核心文档。五组件联合记录归主要责任组件的 evidence/，其他组件通过链接复用，不新建仅为容纳运行日志的工程 Spec。保留旧 record-* 与 Controller 验收锚点；索引使用完整路径。

保留四份 JSON 中的候选、SDK、源码/锁文件/日志指纹、原结果与未执行范围。仅归一化个人安装路径、移除用户名分支及无仓库附件的临时位置；不重新计算原日志指纹、不刷新日期，不把脱敏当作重新执行验证。
