---
title: 快速开始
description: 安装 TDesign Flutter 并在已有页面中使用组件。
spline: explain
flutterExample: getting-started
---

## 快速体验

选择对应平台体验官方 Demo：

| 体验方式 | 入口 |
| --- | --- |
| Android 真机体验 | [下载官方 Demo APK](https://tdesign.gtimg.com/flutter/tdesign_flutter_example.apk)，或扫码下载。<br /><img src="/assets/qrcode/t_apk_qrcode.png" alt="官方 Android Demo APK 下载二维码" width="160" /> |
| iOS 体验 | 从[版本发布页](https://github.com/Tencent/tdesign-flutter/releases)下载对应源码，运行其中的 `tdesign-component/example` 工程。 |

## 接入

从 0.2.7 升级时，请先阅读 [1.0 迁移指南](./migration-0.2.7-to-1.0.md)。1.0 包含不兼容的接口与默认行为变化，不能只替换组件前缀。

TDesign Flutter 1.2.0 要求 Flutter ≥ 3.47.0、Dart ≥ 3.13.0 且 < 4.0.0。

### 添加依赖

在应用的 `pubspec.yaml` 中添加：

```yaml
dependencies:
  flutter:
    sdk: flutter
  tdesign_flutter: ^1.2.0
```

以下示例直接使用 Material API，需要在应用中添加 `material_ui` 依赖。直接使用 Cupertino API 的应用通过 `flutter pub add cupertino_ui` 添加对应依赖。

```bash
flutter pub add material_ui
```

<a id="material-import-1-2-0"></a>

### 导入组件

TDesign Flutter 1.2.0 使用独立的 `material_ui` 和 `cupertino_ui`，并停止从 TDesign 入口转导出 SDK 内置的 Material 库。应用在直接使用 Material 或 Cupertino API 的文件中，显式导入对应的独立包。只使用 TDesign API 的文件只需导入 TDesign 入口。

直接使用 Cupertino API 的文件导入 `package:cupertino_ui/cupertino_ui.dart`。

从 1.1.2 或更早的 1.x 版本升级时，如果文件使用了原先通过 TDesign 获得的 `MaterialApp` 或其他 Material API，请补上独立包的导入。直接使用 SDK 内置 Material 或 Cupertino API 的文件也应替换相应导入。 [主题迁移说明](./custom-theme.md#material-theme-1-2-0)

### 运行第一个应用

将以下两个代码块按顺序复制到 `lib/main.dart`，然后执行 `flutter run`。点击按钮即可增加计数。

```dart
import 'package:material_ui/material_ui.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';
```

<!-- documentation-example:quick-start:start -->
```dart
void main() => runApp(const MaterialApp(home: CounterPage()));

class CounterPage extends StatefulWidget {
  const CounterPage({super.key});

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const TNavBar(title: Text('TDesign Flutter')),
    body: Center(
      child: TButton(
        colorPreset: TButtonColorPreset.primary,
        onPressed: () => setState(() => _count += 1),
        child: Text('点击次数：$_count'),
      ),
    ),
  );
}
```
<!-- documentation-example:quick-start:end -->

如果应用已有 `MaterialApp` 和页面，只复制按钮及其业务状态即可。`onPressed: null` 会禁用按钮；需要操作的按钮必须传入回调。

<span id="自定义主题" aria-hidden="true"></span>

## 下一步

- [自定义主题](./custom-theme.md)
- [明暗主题切换](./custom-theme.md#明暗模式)
- [国际化](./internationalization.md)
- [组件概览](./overview.md)
- [常见问题](./faq.md)
