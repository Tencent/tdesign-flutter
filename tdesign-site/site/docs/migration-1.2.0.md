---
title: TDesign Flutter 1.2.0 导入与升级
---

# TDesign Flutter 1.2.0 导入与升级

本文适用于 TDesign Flutter 1.2.0。最低支持 Flutter 3.47.0 和 Dart 3.13.0。使用更早版本的 Flutter 时，可以继续使用 TDesign Flutter 1.1.2。

## 单依赖、单导入

在应用的 `pubspec.yaml` 中声明 `tdesign_flutter: ^1.2.0`，然后运行 `flutter pub get`。

TDesign 主入口转导出官方独立的 `material_ui`。应用使用此入口即可访问 `MaterialApp`、`Scaffold`、`ThemeData` 和 TDesign 组件。TDesign 在包内声明 `material_ui` 和 `cupertino_ui` 依赖，其中 `cupertino_ui` 仅供组件内部使用，主入口不转导出。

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

## 维护约定

### 为什么保留单导入

1.1.2 的快速开始已经把单导入作为默认接入方式。沿用这个入口，原先只导入 TDesign 的应用可以继续从同一个库取得 `MaterialApp` 和 TDesign 组件，并将 `TThemeBuilder` 生成的主题直接交给应用。文档、Demo 和模板统一使用这套写法。

转导出也让 Material 的公开名称进入 TDesign 入口。上游增删符号或调整公开类型时，需要一起检查应用的导入、主题和样式。新增 TDesign API 时，能用自身类型或 Flutter 基础类型表达的契约，优先使用这些类型，避免扩大对 Material 类型的依赖。

### 如何升级 `material_ui`

- Pub 根据应用和各依赖包的版本约束解析出一个共用的 `material_ui` 版本。如果约束没有交集，依赖解析会失败。
- 将依赖下限设为 TDesign 实际需要且已验证的最低版本。只有开始使用更高版本的 API，或最低版本无法维持既有行为时，才提高下限。
- 在最低支持的 Flutter 上，分别用依赖下限和最新可解析版本验证。用只依赖、只导入 TDesign 的下游应用检查 `MaterialApp`、`TThemeBuilder`、`ButtonStyle` 和本地化弹层，再检查明暗主题、开关、文本选择以及现有视觉基线。
