# HarmonyOS HAP 构建

TDesign Flutter 1.2.0 的 HarmonyOS 示例使用稳定版 OH-Flutter `3.47.9-ohos-1.0.0`、JDK 21 和 HarmonyOS CLI `26.0.0.821`。示例的编译和目标 API 为 26，最低兼容 API 为 24（`6.1.1(24)`）。该版本的 `@ohos/flutter_ohos` 要求最低 API 24，使用 API 12 会在 Hvigor 合并配置时失败。把 Flutter、Java、ohpm、hvigorw 加入 PATH，并将 `HOS_SDK_HOME` 指向命令行工具的 SDK 目录。 [OH-Flutter 发布说明](https://gitcode.com/oh-flutter/flutter_flutter)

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

如果应用已有 `pubspec_overrides.yaml`，先保留一份独立备份，再把备份传给脚本。不要将原文件本身用作模板。以下命令使用尚不存在的备份路径。

```bash
app=/path/to/your_app
cp -n "$app/pubspec_overrides.yaml" "$app/pubspec_overrides.before-ohos.yaml"
python3 .github/ohos/prepare_dependencies.py "$app" --template "$app/pubspec_overrides.before-ohos.yaml"
```

模板使用块状 `dependency_overrides`，不能已有两个 UI 包的覆盖项。再次执行时使用同一份模板。若当前配置与备份或预期生成结果不一致，脚本会停止写入。请先比较差异并保留自己的改动。切回上游 Flutter 时恢复备份，原本没有覆盖文件的项目则移除生成的文件，再运行 `flutter pub get`。

## 维护范围

路径覆盖会固定 UI 包的版本。构建前请确认应用及其依赖兼容 `material_ui 1.14.0` 和 `cupertino_ui 1.1.8`，尤其不要用旧补丁强制替换依赖要求的更高版本。升级时同步核对组件与应用的版本范围、归档校验值及补丁，重新构建并验证交互。

当 OH-Flutter 与对应的上游 UI 包可以在不覆盖该包的情况下构建 HAP，并在设备上验证弹层、输入和手势后，可按包移除补丁。两个包均无需适配后，再移除这一步构建准备，保留仍需使用的插件覆盖。
