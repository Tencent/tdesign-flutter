# HarmonyOS HAP 构建

TDesign Flutter 1.2.0 的 HarmonyOS 示例使用稳定版 OH-Flutter `3.47.9-ohos-1.0.0`、JDK 21 和 HarmonyOS CLI `26.0.0.821`。示例以 API 26 编译，目标和最低运行 API 都是 26。把 Flutter、Java、ohpm、hvigorw 加入 PATH，并将 `HOS_SDK_HOME` 指向命令行工具的 SDK 目录。 [OH-Flutter 发布说明](https://gitcode.com/oh-flutter/flutter_flutter)

## 构建示例

在仓库根目录执行以下命令。准备脚本需要 Python 3.9 或更高版本、`curl` 和 `patch`。

```bash
python3 .github/ohos/prepare_dependencies.py tdesign-component/example \
  --template .github/ohos/pubspec_overrides.yaml
cd tdesign-component/example
flutter pub get
flutter build hap --no-pub --debug --no-codesign --target-platform ohos-arm64
```

脚本从 pub.dev 下载固定版本的 `material_ui` 和 `cupertino_ui`，校验归档并为 OH-Flutter 的 `TargetPlatform.ohos` 补齐平台分支。两套包保留原包名和 Dart 导入路径。示例模板同时保留 `image_picker`、`shared_preferences` 和 `url_launcher` 的 OHOS Git 依赖。

离线环境可用 `--archive-directory` 提供预下载的 Pub 归档，文件名保持为 `material_ui-1.14.0.tar.gz` 和 `cupertino_ui-1.1.8.tar.gz`。执行 `flutter clean` 后需重新准备补丁包。

本地产物位于 `ohos/entry/build/default/outputs/default/entry-default-unsigned.hap`。GitHub Actions 也使用同一准备流程，在工作流的 Artifacts 中上传未签名调试包。需要在设备上安装时，请在 DevEco Studio 中配置调试签名。

## 在自己的应用中使用

同时使用 TDesign 和 Material 的应用需分别声明并导入 `tdesign_flutter` 和 `material_ui`。使用该 OH-Flutter SDK 构建时，从 TDesign Flutter 源码目录运行准备脚本，并传入应用根目录。

```bash
python3 .github/ohos/prepare_dependencies.py /path/to/your_app
```

如应用已有 `pubspec_overrides.yaml`，可先备份原文件，再用 `--template` 传入备份，以合并应用自己的插件覆盖项。切换到上游 Flutter 构建其他平台时，移除生成的 OHOS 覆盖文件，或恢复自己的原覆盖配置，再运行 `flutter pub get`。
