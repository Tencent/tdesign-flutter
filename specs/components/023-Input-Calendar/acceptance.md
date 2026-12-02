# Calendar 验证范围与结论

## 本次范围

2026-10-20 原记录整理；未重跑组件、Golden、设备或远端CI。以下结论仅限原候选与范围。

## 已有验证结论

| 原记录范围 | 原文可追溯标识与环境 | 有界结论 |
| --- | --- | --- |
| 既有记录 | `35b20b99`；Flutter 3.32.0 / 3.47.0 / 3.44.0 | 组件与布局：有明确通过记录（限原范围）；Demo 与消费：有明确通过记录（限原范围）；静态检查：有明确通过记录（限原范围）；Golden：有明确通过记录（限原范围）；设备：仅按下文的实际操作与未覆盖范围解释 |

各标识可能对应不同阶段，不能合成一次完整验证；候选或日志缺失时仍需复核。

## 验证范围与未覆盖项

- 按 componentTestSuites 当前登记逐文件运行 flutter test --no-pub --coverage，再执行 dart run tool/check_component_coverage.dart calendar。工具自测单独统计，不混入组件数。
- 运行真实 Demo 功能测试和 run_visual_regression.dart 登记的 Golden；没有更新图片。Android/iOS 真机尚未验证。
- 日期格快照更新回归验证旧快照不变、新内容与区间连接重建。公开 notifier 删除为 breaking；构造迁移见 plan.md，builder 读取 selectType 保持。

## 必要证据与追溯

未绑定唯一候选的结果不作为当前通过证明；旧命令与流水由Git历史追溯。

当前待办见 [tasks.md](./tasks.md)；实际执行入口见[贡献规范](../../../CONTRIBUTING.md#组件测试与-ci-回归门禁)。清理不关闭未完成项。

原始 [Figma 设计参考](evidence/figma-calendar-demo-top.png)作为独有设计依据保留；运行截图不重复归档。视觉回归引用 [Calendar Golden](../../../tdesign-component/example/test/calendar/calendar_demo_golden_test.dart)及其基线，历史结果不作为本次执行证明。

## 2026-12-02 弹层示例安全区验证

8 个弹层日历示例显式开启 `useSafeArea`，示例功能测试新增逐入口的底部安全区几何断言（修复前面板底边贴屏幕边缘，修复后位于安全区之上）。macOS、Flutter 3.47.6 本地：Calendar 示例功能测试 33 项通过，`flutter analyze --fatal-infos` 无诊断，示例代码片段、Demo 结构与片段分析检查通过；Calendar Golden 结果与 develop 完全一致（测试视图无安全区，基线不受影响，既有 PNG 不更新）。本地未执行 Flutter 3.32.0 与 Android / iOS 设备验证，远端 CI 需按 PR head 核对。
