# Avatar 验证范围与结论

## 本次范围

2026-10-20 原记录整理；未重跑组件、Golden、设备或远端CI。以下结论仅限原候选与范围。

## 已有验证结论

| 原记录范围 | 原文可追溯标识与环境 | 有界结论 |
| --- | --- | --- |
| 既有记录 | `ee9266bd`、`6433854a`；Flutter 3.32.0 / 3.47.0 | 组件与布局：有明确通过记录（限原范围）；Demo 与消费：有明确通过记录（限原范围）；静态检查：有明确通过记录（限原范围）；Golden：有明确通过记录（限原范围） |

各标识可能对应不同阶段，不能合成一次完整验证；候选或日志缺失时仍需复核。

## 验证范围与未覆盖项

原验收未进一步列出未覆盖项；本次未补做新候选验证，不能从历史通过记录外推全部状态、平台或设备。

## 必要证据与追溯

未绑定唯一候选的结果不作为当前通过证明；旧命令与流水由Git历史追溯。

当前待办见 [tasks.md](./tasks.md)；实际执行入口见[贡献规范](../../../CONTRIBUTING.md#组件测试与-ci-回归门禁)。清理不关闭未完成项。

## 先前自动增长候选验收（历史范围）

采用用户最终裁定：NavBar 按官方 AppBar 限制标题继承字号，其他组件保留完整系统字号。证据目录 final-text-policy/manifest.json、android-summary.json、ios-summary.json 及各端 report.json；旧原型截图不作为当前候选证明。

Flutter 3.32.0 / 3.47.8 各 1,076 项注册组件、共享文字及接口消费方回归通过；严格 analyze 无诊断。生产 LH/LF：Button 548/552（99.28%）、NavBar 161/161（100%）、Avatar 308/315（97.78%）、Search 275/285（96.49%）、Text 436/448（97.32%）。API 生成并 --check 通过，公开默认构造参数与 HEAD 一致。

Android 17 手机和 iOS 18.2 iPhone 16 模拟器各 630 条测量、107 张截图。覆盖七组中文/英文/日文/韩文/数字/混排、Text/TText（Search 为组件内部文字）、1/2/3 倍、Button 四规格、NavBar 普通/Scaffold、Search、Avatar 三尺寸两形状及列表/头像组。每端 630 条有效缩放均符合策略、原生段落高度未压缩、纵向文字包络无超出；NavBar 标题缩放为 1/1.34/1.34、内容高度始终48，正文 top=NavBar bottom。Search 输入与操作文字基线差为0；头像组已实际滚至末尾。

设备使用系统字体，倍数通过应用内 TextScaler.linear 设置，未修改设备系统 font_scale。显式排版/字号覆盖及固定父约束仍由调用方控制；不保证任意约束或逐字形光学留白完全相同。全局 Text/TText 与 ExamplePage 未修改，不新增公开 API。原始 #1233 版本/机型环境未覆盖，Linux Golden 与实体 iPhone 未验收；不把本地结果外推为所有环境通过。上述验收在提交前完成；后续仅推送功能分支，不代表已合并或发布。

## 固定尺寸文字候选验收（2026-12-08，本地未提交）

基于 `4e0f803dc2fa1a358584c9d3512ae765f67ce9de` 的工作区候选；Avatar 生产文件 SHA-256：`cbecbfa93b47f1aec21502f3a569bfbfa077202917da0de0c9c38ff0346fa6be`。冻结源文件及完整指纹见本次交付的 `avatar-fixed-ellipsis/manifest.json`，不把 HEAD 当作已包含工作区修改。

Flutter 3.32.0 / 3.47.8 各 246 项 Avatar、Cell 与文字相关功能回归通过，`flutter analyze --fatal-infos` 均无诊断；Avatar 生产 LH/LF 为 386/394（97.97%）。新增测试仍在现有注册文件中，未新增调度入口。默认文字使用原生字体行高；显式行高、段落控制、自定义 Widget 不据此强制重排。

Android 17 手机与 iOS 18.2 iPhone 16 模拟器使用系统字体及应用内 TextScaler.linear(1/2/3)，未修改系统 font_scale。每端四方案共 1,920 条记录，其中本地候选 480 条；360 条独立头像尺寸记录均为原有 40/48/64，缩放输入保持原倍数，所测段落自然高度未被压缩。每端 60 张对比截图另行交付，不存入 Spec。组合对比中的 RenderFlex 报错及条纹属于对照的自动增长候选；当前固定尺寸候选的窄列表由独立回归验证，不能将四方案总错误列表称为零错误。

范围包含 Text/TText、中文单字/双字/三字、英文、日文、韩文、数字、混排、长英文、手动换行，以及三尺寸、圆/方、列表与头像组。像素诊断在默认小圆头像上逐项比较外圈裁剪开关，48 组字体/缩放/文案组合有可见文字像素且未因外圈损失；同时验证完整语义和窄列表无横向溢出。测试独立字体包含省略号与样本字符，不改变既有共享 Golden。

实际可见字号由 FittedBox 在空间不足时缩小；小头像 3 倍时可能只剩“…”；这不是完整系统字号、任意文案完整显示的保证。显式段落配置及任意自定义内容仍由调用方控制。实体 iPhone、Linux Golden 与完整发布基线兼容性尚未验收；不修改旧基线，不合并、不发布、不推送。

## 最终整理复核（2026-12-08，本地未提交）

基于 `4e0f803dc2fa1a358584c9d3512ae765f67ce9de` 的工作区整理；Avatar 生产文件 SHA-256：`307fdc4937b421fbaa2d4618ec9b67f6551c1739b4ae473e1a3441b27948bdc3`。完整源指纹和日志绑定本次交付的 `avatar-final-review/manifest.json`。本次补充 child/dimension 用户说明，明确小头像大字号可能仅显示“…”；删除无调用的自动增长主题判断桥接，并清理 Button/Search/NavBar 说明中的旧 Avatar 增长引用。公开构造参数不变，未新增 API，未提交、未推送。

Flutter 3.32.0 / 3.47.8 各 960 项四组件、共享文字及直接消费者回归通过，严格 analyze 均无诊断；Avatar 生产覆盖率 386/393（98.22%），Button/NavBar/Search 均通过 95% 门槛。API 57 份重新生成并 --check 通过，git diff --check 无问题。

Avatar 渲染主体相对前节设备候选仅有注释变化；Theme 仅修改文档、删除不再被调用的内部 bridge。前节 480 条/端系统字体设备测量及截图仍绑定当时源指纹，本节不声称重新采集。当前全部文字绘制仍由原生 RenderParagraph 完成；共享 RenderObject 只处理布局，TextPainter 只测量，没有 Canvas/CustomPainter 描字、逐语言像素偏移或图片回贴。Avatar 测量/省略分支较多，维护成本高于其他组件；继续局限在默认直接文本，保留显式排版控制和已有回归，不新增字体算法。

Linux Golden、实体 iPhone 与发布基线兼容性裁定仍在 tasks.md 保留，不以本次检查关闭。

## Standalone ellipsis icon candidate (2026-12-08, local only)

Base: `4eea110817b6ca89241d3a9b8e27897be1df5090`; Avatar SHA-256: `1a34ee40fc9474455f6a93a4e93b111b8d2f53d09af9af02f440172cbec3eca1`. Frozen source, before-source, logs and screenshots: `avatar-marker-centered/manifest.json`. No commit or push.

The standalone fallback uses existing TIcons.ellipsis, retaining resolved color, local fitted size and full semantics (label, identifier, direction, excluded icon semantics). Native trailing text ellipsis and outer dimensions remain unchanged. No public API added or custom pixel drawing.

Flutter 3.32.0 and 3.47.8 each passed 130 focused Avatar/shared-slot tests and strict analyze; Avatar production coverage 393/400 (98.25%). API generation/check passed.

Android 17 phone and iOS 18.2 simulator each produced 840 before/after records (420 candidate records), 18 screenshots with 1/2/3 app-local text scales and no runtime errors. Icon layout-center error is below 0.001dp. Maximum visible icon-ink vertical offset: Android 0.308dp, iOS 0.167dp (within one physical pixel). The Android small Chinese two-character label at 2x/3x had baseline ellipsis ink offset +6.615dp before, versus approximately +0.308/0dp after. Pixel inspection is test evidence only, never production layout.

Non-icon paths retained identical text and native-ellipsis status in 230 Android and 224 iOS candidate records. The iOS small default two-character label already triggered the standalone fallback at 1x before this change; that trigger-policy difference remains separately tracked in tasks.md. Physical iPhone, Linux Golden and release compatibility remain outside this local evidence.

## iOS 一倍双字误省略修复（2026-12-08，本地候选）

基于上述未提交的独立图标候选继续修复；改前完整源码、原始 iOS 测量、当前源码指纹和日志绑定本次交付的 `avatar-ios-default-label/manifest.json`。本轮未提交、未推送，不新增公开 API。

实测 PingFang SC 14号、600字重的“按钮”自然宽度为 28.5880126953125dp，行高约20dp。旧40dp圆形头像固定内接正方形仅允许28.2842712474619dp，导致没有任何原文字形可保留，转为独立省略图标。问题是组件安全区域过窄，不是字体缺陷。现按实际行框高度求圆角截面宽度，保留原纵向适配上限；该实例可用宽度为34.64101615137755dp。

Flutter 3.32.0 / 3.47.8 各134项 Avatar及共享文字槽回归通过，严格 analyze 均无诊断；生产覆盖率在3.32测得400/407（98.28%）。新增小数宽度双字用例验证外框40dp、字号14、实际绘制不缩小、未省略，且文字矩形四角位于圆角边界内；既有语义、末尾原生省略、独立图标中心与圆形裁剪像素诊断继续通过。API57份 --check 通过。

Android 17真机与iOS 18.2模拟器分别完成840条改前改后记录（每端420条候选）、18张含1/2/3倍的同屏对比截图；两端无Flutter运行错误，40/48/64及显式160dp外尺寸保持原值。每端14条一倍“按钮”记录（三尺寸两形状及显式宽尺寸、Text/TText）均完整显示且绘制缩放为1.0；iOS small实例的字号保持14，外框保持40dp。两端现有独立图标的中心误差小于0.001dp；2/3倍仍按固定尺寸规则省略，未承诺完整系统大字号和任意文案同时可见。

该规则对所有平台、语言和圆角统一生效，无iOS/中文特判、固定补偿像素或字体重绘。实体iPhone、Linux Golden及发布兼容性门槛仍未验收；前节记录的旧1倍误省略已由本节局部候选解决。

## 合并推送后的稳定性复核（2026-12-08）

两处修复共同绑定代码提交 `dd9aff95b3e32e5e881e4800feeb9f079a0df742`。原始命令、日志及逐轮结果在本次交付 `avatar-stability-review/runs.json`，不将此前134项单次通过直接认定为稳定性结论。

Flutter 3.32.0 / 3.47.8 各使用随机顺序种子17、271、2026独立运行3轮 Avatar/共享文字槽测试，每轮134项，共804次用例执行，零失败、零重试。每个SDK首轮前重建测试资源缓存，后两轮复用；没有清空全部SDK缓存，也没有自动重试掩盖失败。固定测试字体、视口和语义/几何断言使结果与宿主系统字体解耦；实际iOS字体缺陷另由前节系统字体设备证据覆盖。

同一代码提交在双版本各完成976项四组件、共享文字及直接消费者回归（随机种子1031），全部通过；严格 analyze 均无诊断，Avatar/Button/NavBar/Search生产覆盖率均达到95%门槛。57份生成API文档 --check 通过。公开构造参数未变化，Button/NavBar/Search及共享文字生产代码没有被这两处Avatar修复改动。

此次结果说明在上述本机环境和重复次数内未观察到偶发失败，不代表所有平台永久无波动。GitHub该代码提交的push工作流仅查到sync-to-cnb成功，未查到pull_request回归；不能将同步成功视为组件CI通过。Linux Golden、实体iPhone及发布兼容性仍由tasks.md保留。后续纯文档收敛不改变已验证的生产或测试代码，使用相同源码/资源指纹关联这些结果。
