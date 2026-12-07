# 环境变量配置

GitHub Actions 的 `Build / Ohos / HAP` 使用 JDK 21、HarmonyOS CLI `26.0.0.821` 和 CPF Flutter `3.41.9+ohos-1.0.4`。CI 以 API 26 编译，生成目标 API 24 的未签名 ARM64 Debug HAP。通过构建后，在该次工作流的 Artifacts 中下载 `tdesign_flutter_<组件版本>_<7 位提交 SHA>-ohos.zip`，解压后得到 `tdesign_flutter_<组件版本>_<7 位提交 SHA>.hap`。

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
export TOOL_HOME=~/development/commandline-MacArm-5.0.3.402/command-line-tools
export DEVECO_SDK_HOME=$TOOL_HOME/sdk
export PATH=$TOOL_HOME/ohpm/bin:$PATH
export PATH=$TOOL_HOME/hvigor/bin:$PATH

```

# 开发环境
node16
java jdk 17
python3.11
DevEco Studio NEXT Developer
# 3.35.7 起 Engine 源码已合并进 flutter_flutter 的 `engine/` 目录，无需单独克隆
https://gitcode.com/CPF-Flutter/flutter_engine/blob/master/README.md
https://gitcode.com/CPF-Flutter/flutter_flutter
