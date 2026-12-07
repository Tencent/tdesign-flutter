# 环境变量配置

GitHub Actions 的 `Build / Ohos / HAP` 使用 JDK 21、HarmonyOS CLI `26.0.0.821` 和 CPF Flutter `3.41.9+ohos-1.0.4`。CI 使用编译 SDK 26.0.0，生成目标 API 24 的未签名 ARM64 Debug HAP。通过构建后，在该次工作流的 Artifacts 中下载 `tdesign_flutter_<组件版本>_<7 位提交 SHA>-ohos.zip`，解压后得到 `tdesign_flutter_<组件版本>_<7 位提交 SHA>.hap`。

## 本地打包

工程默认使用编译 SDK 26.0.0、目标 API 24 和模型版本 6.0.0。项目签名配置为空，可直接构建未签名调试包。需要安装到要求签名的设备时，在 DevEco Studio 中配置自己的签名。

本机使用 CPF Flutter 3.41.9+ohos-1.0.4、JDK 21 和 HarmonyOS CLI 26.0.0.821。把 Flutter、Java、ohpm、hvigorw 加入 PATH，并将 HOS_SDK_HOME 指向命令行工具的 sdk 目录。这些开发机环境设置可写入 shell 配置，后续终端继续使用。

首次准备鸿蒙依赖，在仓库根目录执行：

```bash
cd tdesign-component/example
cp ../../.github/ohos/pubspec_overrides.yaml pubspec_overrides.yaml
flutter pub get
```

本地的 pubspec_overrides.yaml 已被 Git 忽略，保留后每次解析依赖都会生效。构建前按仓库的 Demo 资源生成流程准备 API 文档和示例片段，然后执行：

```bash
flutter build hap --debug --no-codesign --target-platform ohos-arm64
```

本地产物位于 ohos/entry/build/default/outputs/default/entry-default-unsigned.hap。切换回其他平台前，删除本地 pubspec_overrides.yaml 并重新执行 flutter pub get。

> **仓库迁移**：Flutter OH 相关仓库已迁移至 [CPF-Flutter](https://gitcode.com/CPF-Flutter)，旧的 `gitee.com/openharmony-sig` 地址不再维护。
> - Flutter SDK：[CPF-Flutter/flutter_flutter](https://gitcode.com/CPF-Flutter/flutter_flutter)
> - Flutter Engine：[CPF-Flutter/flutter_engine](https://gitcode.com/CPF-Flutter/flutter_engine)
> - 最新环境搭建以[官方指导](https://gitcode.com/CPF-Flutter/flutter_samples/blob/master/docs/ohos/getting-started/flutter-oh-env-setup.md)为准。

```bash
# https://chromium.googlesource.com/chromium/tools/depot_tools.git
export PATH=~/development/depot_tools:$PATH

export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
# Flutter OH SDK（已迁移到 CPF-Flutter）
export FLUTTER_GIT_URL=https://gitcode.com/CPF-Flutter/flutter_flutter.git

# https://gitcode.com/CPF-Flutter/flutter_flutter.git
export PATH=$PATH:~/development/flutter_flutter/bin

# HarmonyOS SDK 需要申请华为开发者：https://juejin.cn/post/7355779183148875803
# https://developer.huawei.com/consumer/cn/deveco-developer-suite/enabling/kit?currentPage=1&pageSize=100
export TOOL_HOME=~/development/commandline-26.0.0.821/command-line-tools
export HOS_SDK_HOME=$TOOL_HOME/sdk
export PATH=$TOOL_HOME/bin:$TOOL_HOME/tool/node/bin:$PATH

```

# 开发环境
Node 使用 HarmonyOS CLI 自带版本
Java JDK 21
DevEco Studio NEXT Developer
# 3.35.7 起 Engine 源码已合并进 flutter_flutter 的 `engine/` 目录，无需单独克隆
https://gitcode.com/CPF-Flutter/flutter_engine/blob/master/README.md
https://gitcode.com/CPF-Flutter/flutter_flutter
