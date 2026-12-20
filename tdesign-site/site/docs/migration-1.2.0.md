---
title: TDesign Flutter 1.2.0 导入与升级
---

# TDesign Flutter 1.2.0 导入与升级

本文适用于 TDesign Flutter 1.2.0。最低支持 Flutter 3.47.0 和 Dart 3.13.0。使用更早版本的 Flutter 时，可以继续使用 TDesign Flutter 1.1.2。

## 单依赖、单导入

在应用的 `pubspec.yaml` 中声明 `tdesign_flutter: ^1.2.0`，然后运行 `flutter pub get`。

TDesign 主入口转导出官方独立的 `material_ui`。应用使用此入口即可访问 `MaterialApp`、`Scaffold`、`ThemeData` 和 TDesign 组件。TDesign 自己声明组件内部使用的 `material_ui` 和 `cupertino_ui`，由 Pub 解析。TDesign 入口的 Cupertino 使用限于组件内部。

```dart
import 'package:tdesign_flutter/tdesign_flutter.dart';

void main() {
  final tokens = TThemeData.defaultData();

  runApp(
    MaterialApp(
      theme: TThemeBuilder.light(tokens),
      darkTheme: TThemeBuilder.dark(tokens),
      home: Scaffold(
        appBar: const TNavBar(title: Text('TDesign Flutter')),
        body: Center(
          child: TButton(
            onPressed: () => debugPrint('TDesign button pressed'),
            child: const Text('点击按钮'),
          ),
        ),
      ),
    ),
  );
}
```

## 从 1.1.2 升级

- 原先只导入 `tdesign_flutter.dart` 的文件继续使用同一个入口。
- 显式导入旧 SDK `package:flutter/material.dart` 的文件，改用 TDesign 入口取得 Material API。应用入口、主题、按钮样式和 Material 本地化委托需要来自同一套 Material。
- `TThemeBuilder.light()` 和 `TThemeBuilder.dark()` 返回独立 Material 的 `ThemeData`。传入 TDesign 组件的 `ButtonStyle` 也要使用同一套类型。给旧类型加导入前缀或 `hide` 可以解决名称歧义，类型归属仍然不同。

## HarmonyOS

HarmonyOS 构建使用稳定版 `3.47.9-ohos-1.0.0`，示例使用 API 26。构建准备为两个独立 UI 包补齐 `TargetPlatform.ohos` 分支，也保留示例使用的 `image_picker`、`shared_preferences` 和 `url_launcher` 的版本。应用仍使用同一个 TDesign 依赖和导入。
