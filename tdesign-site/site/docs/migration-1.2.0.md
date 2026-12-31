---
title: TDesign Flutter 1.2.0 导入与升级
---

# TDesign Flutter 1.2.0 导入与升级

本文适用于 TDesign Flutter 1.2.0。最低支持 Flutter 3.47.0 和 Dart 3.13.0。使用 Flutter ≥ 3.32.0 且 < 3.47.0 时，可继续使用 TDesign Flutter 1.1.2。

**破坏性变更**：1.0.0 至 1.1.2 的 TDesign 主入口转导出 Flutter SDK 内置的 Material。1.2.0 移除该转导出，改为在组件内部依赖独立的 `material_ui` 和 `cupertino_ui`，主入口不转导出这两个包。原先只导入 TDesign 的代码可能需要补充导入，包括只用到 `Widget`、`BuildContext` 或 `Text` 的文件。

## 新项目接入

应用同时使用 TDesign 和 Material 时，在项目根目录执行以下命令：

```bash
flutter pub add tdesign_flutter material_ui
```

在使用两套组件的文件中分别导入两个包。以下示例使用 `material_ui` 提供的 `MaterialApp` 和 `Scaffold`，并通过 TDesign 的 `TThemeBuilder` 设置明暗主题。

```dart
import 'package:material_ui/material_ui.dart';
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

## 从 1.0.0 至 1.1.2 升级

`^1.1.2` 允许解析到 1.2.0。若暂时无法迁移，可将依赖约束设为 `tdesign_flutter: ">=1.1.2 <1.2.0"`，运行 `flutter pub get` 并核对锁文件。完成迁移后再更新约束。

### 1. 更新应用依赖

如果应用直接使用 Material API，在 `pubspec.yaml` 的 `dependencies` 中同时声明两个包。以下约束适用于本文的 1.2.0 示例，保留项目中已有的 Flutter SDK 和其他依赖。

```yaml
dependencies:
  tdesign_flutter: ^1.2.0
  material_ui: ^1.14.0
```

修改后运行 `flutter pub get`。如果整个应用只使用不依赖 Material 宿主的组件和 Flutter 基础类型，无需额外声明 `material_ui`。只有应用直接使用独立 Cupertino API 时，才需要自行声明并导入 `cupertino_ui`。

### 2. 按文件调整导入

| 旧代码 | 迁移方式 |
| --- | --- |
| 只导入 TDesign，同时使用 `MaterialApp`、`Scaffold` 或 `ThemeData` | 保留 TDesign 导入，增加 `import 'package:material_ui/material_ui.dart';` |
| 同时导入 TDesign 和 `package:flutter/material.dart` | 将旧 SDK Material 导入替换为 `package:material_ui/material_ui.dart` |
| 已经导入独立的 `material_ui` 和 TDesign | 保留两条导入，检查依赖约束是否兼容 |
| 除 TDesign 外只用到 `Widget`、`BuildContext`、`Text` 等基础类型 | 增加 `import 'package:flutter/widgets.dart';` |
| 原先通过 TDesign 取得 Material API，文件中没有使用 TDesign API | 将 TDesign 导入替换为独立 Material 导入 |

例如，原先只导入 TDesign 的页面如果使用了 `Scaffold`，只需补充一条导入：

```diff
+import 'package:material_ui/material_ui.dart';
 import 'package:tdesign_flutter/tdesign_flutter.dart';
```

<a id="material-host"></a>

### 3. 检查应用入口、主题和本地化

单个文件只导入 `widgets.dart` 和 TDesign，并不能保证整个应用具备组件所需的祖先。请从应用入口开始迁移，确保打开浮层时所用的 `Navigator` 也位于正确的宿主下。

- 使用 `material_ui` 的 `MaterialApp` 和 `Scaffold`。旧 SDK 的 `MaterialApp` 提供不同类型的本地化资源，即使页面编译通过，调用 `TDialog.show`、`TPopup.show` 或显示轮播控制按钮时仍可能找不到独立包的 `MaterialLocalizations`。
- 多语言应用保留自己的 `AppLocalizations.delegate`，同时使用 `material_ui` 导出的 `GlobalMaterialLocalizations.delegates`，详见[国际化](./internationalization.md)。仅使用 SDK 生成的委托列表不能替代独立包的委托。
- 使用 `WidgetsApp` 或 `CupertinoApp` 时，不能假设宿主已提供独立 Material 的主题、本地化和 `Material` 祖先。使用依赖这些资源的组件时，建议采用上面的独立 Material 入口。

`TThemeBuilder.light()` 和 `TThemeBuilder.dark()` 返回独立 Material 的 `ThemeData`。请检查应用入口、主题、传给 TDesign 的 `ButtonStyle` 和 Material 本地化委托，确保来自同一套 Material。导入前缀或 `hide` 可以消除同名歧义，但无法让两套库中不同的类型互换。

运行 `flutter analyze`，根据提示补齐缺失的导入并清理冗余导入。再运行 `flutter test`，重点检查明暗主题、按钮样式和本地化弹层。

## Material 版本兼容

[Pub 添加依赖](https://dart.dev/tools/pub/cmd/pub-add)时会结合当前 SDK 和其他依赖选择兼容的稳定版本。新项目同时添加两个包时，无需预先指定 Material 版本。要使用特定的 TDesign 版本，请显式声明约束，并在 `pubspec.lock` 中确认实际解析结果。

应用和 TDesign 共用一个 `material_ui` 版本。假设选中的 TDesign 版本要求 `material_ui: ^1.14.0`，即 `>=1.14.0 <2.0.0`，则有以下情况（版本号仅作示例）：

| 应用对 `material_ui` 的约束 | 解析结果 |
| --- | --- |
| 新项目同时添加两个包，未指定版本 | 即使已有 2.x，选中上述 TDesign 版本时也只能使用满足约束的 1.x |
| `^1.16.0` | 可选范围为 `>=1.16.0 <2.0.0`，还需满足 SDK 和其他依赖的约束 |
| `^2.14.0` | 与上述 TDesign 版本的约束没有交集，无法同时使用 |

如果已有项目要求 Material 2.x，请选择明确支持 2.x 的 TDesign 版本。若暂无兼容版本，可在确认业务代码兼容后改用 1.x，或暂缓升级。删除一条 `import` 无法解决依赖冲突，也不建议用 `dependency_overrides` 强行跨主版本。

## 维护取舍

分别导入后，Material 新增的公开名称不会自动进入 TDesign 主入口。代价是旧项目需要逐个调整依赖转导出的文件，直接使用 Material 的应用也需要维护自己的版本约束。TDesign 仍然依赖 Material，公开 API 中的 `ThemeData`、`ButtonStyle` 等类型仍需跟随上游检查兼容性。

维护 `material_ui` 时，将依赖下限设为实际需要且已验证的最低版本。在最低支持的 Flutter 上，分别用最低版本和最新可解析版本验证双导入示例、主题、按钮样式、本地化弹层及视觉基线。上游发布新主版本后，先验证新旧版本的 API 和行为兼容性，再决定是否放宽版本范围。
