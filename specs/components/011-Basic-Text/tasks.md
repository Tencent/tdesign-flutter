# Text 未完成事项

## 原记录明确未关闭

- [ ] 在 iOS、Android 和 Web 实机完成视觉与交互人工验收
- [ ] iOS：中英文、emoji、富文本、缩放和 baseline 无异常
- [ ] Android：中英文、emoji、富文本、缩放和 baseline 无异常
- [ ] Web：字体加载、缩放、富文本和容器布局无异常

## 验收入口

当前文字布局契约、已完成门禁与证据见 [acceptance.md](./acceptance.md)。历史设备、设计与发布待办仍按下列事项保留。



## 默认文字布局交付

- [x] 完成双版本独立组件回归与覆盖率登记；测试按组件归属维护，不用合并覆盖率替代独立门禁。
- [x] 逐图审查 Linux Flutter 3.32.0 Golden 并通过精确复跑；本轮结构整理保持原基线不变。
- [ ] 复核发布基线兼容性；不因没有新增 API 自动认定为 patch。
- [ ] 复核 #1233 原报告的 Flutter 版本和设备环境；当前结果不自动关闭该 issue。

验收结果见 [acceptance.md](./acceptance.md)。
