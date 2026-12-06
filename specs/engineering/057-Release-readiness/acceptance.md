# 057-Release-readiness 验证范围与结论

<a id="source-057"></a>
<a id="source-058"></a>
<a id="source-071"></a>
<a id="source-074"></a>
<a id="source-075"></a>

## 本次范围

2026-10-20 原记录整理；未重跑组件、Golden、设备或远端CI。以下结论仅限原候选与范围。

## 已有验证结论

| 原记录范围 | 原文可追溯标识与环境 | 有界结论 |
| --- | --- | --- |
| 既有记录 | 未绑定唯一完整候选 SHA；SDK 范围未完整标注 | 组件与布局：未提取到可独立确认的通过结论；Golden：未提取到可独立确认的通过结论；设备：仅按下文的实际操作与未覆盖范围解释 |

各标识可能对应不同阶段，不能合成一次完整验证；候选或日志缺失时仍需复核。

## 验证范围与未覆盖项

发布门槛以 [待验收事项](./readiness.md) 和 [人工验收表](./manual-acceptance.md) 为入口；旧基线状态须在新候选上复核。

## 必要证据与追溯

未绑定唯一候选的结果不作为当前通过证明；旧命令与流水由Git历史追溯。

当前待办见 [tasks.md](./tasks.md)；实际执行入口见[贡献规范](../../../CONTRIBUTING.md#组件测试与-ci-回归门禁)。清理不关闭未完成项。

## 2026-10-23 未使用版本工具清理

基线 `8bbbcd21b02dd3e2c83a21d373c8718f0ce0693a`；本分支 `tdesign-component` 源码补丁 SHA-256 `20a818b78aaa9f4714922f8fe8b582ac0b2c383385aebb52c05699a1a2d1da4e`（`git diff 8bbbcd21b02dd3e2c83a21d373c8718f0ce0693a -- tdesign-component` 的 UTF-8 字节）。此标识不包含验收记录本身。

- macOS，Flutter 3.32.0 / 3.47.7：离线解析依赖后执行 `flutter analyze --fatal-infos`，两版均无诊断。
- 扫描组件库、示例和测试的 Dart 文件：无 `VersionUtil`、`kIsFlutterWebAfter320`、`version_util` 消费或导出。
- 冻结 JSON 证据中的旧路径保留，不修改历史指纹；公开包入口和组件 API 未改。外部深层导入被删除的内部 src 文件会失效。
- 未执行全组件功能、Golden、设备、构建或发布验收；不关闭既有发布门槛。最终远端 head CI 待核对。

## 2026-12-02 未使用缩放与节流工具清理

基线 `bbb4129ea6840d0a9ee638b930e544eabcf30116`；本分支 `tdesign-component` 源码补丁 SHA-256 `4783d15bf53f893e7826faafb59924c61f6ba66c6622123a644ea635db8cfa28`（`git diff bbb4129ea6840d0a9ee638b930e544eabcf30116 -- tdesign-component` 的 UTF-8 字节）。此标识不包含验收记录本身。

- macOS，Flutter 3.47.6：在 `tdesign-component` 执行 `flutter analyze --fatal-infos` 无诊断；`flutter test --no-pub test/tool` 181 项通过；`scripts/run-tooling-checks.sh` 的 `api-docs`、`contracts`、`structure` 步骤通过。本地未执行 Flutter 3.32.0，以远端 CI 为准。
- 扫描组件库、示例、测试与工具目录的 Dart 文件：无 `TIntScale`、`TDoubleScale`、`Throttle`、`auto_size`、`util/throttle` 消费或导出；0.2.7 与当前包入口均未导出两者；GitHub 公开代码搜索未发现外部仓库深层导入这两个文件。
- 冻结 JSON 证据中的旧路径保留，不修改历史指纹；公开包入口和组件 API 未改。外部深层导入被删除的内部 src 文件会失效。
- 未执行全组件功能、Golden、设备、构建或发布验收；不关闭既有发布门槛。最终远端 head CI 待核对。
