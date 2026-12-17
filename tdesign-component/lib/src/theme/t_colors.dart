import 'dart:ui';

import 'package:flutter/material.dart';
import 't_theme.dart';

///
/// 业务使用时有两种方法替换主题：
/// 第一种：有独立设计风格的app，明确知道哪些色值用到，哪些设置没用到，有自己设计规范，则可单独配置色值。
/// 第二种：直接接入TDesign，配置所有色值组，此时不需再自定义key-value，可以直接使用。
///
/// 如果业务需要扩展，可以按以下方式定义自己的 ColorData；只要 key 能在主题中找到对应颜色即可。
/// TDesign 主题包含完整色值组，业务可以按需二次封装。未显式配置的颜色通常会按各 getter
/// 的 Token 回退规则取默认值；只有依赖特定业务语义的自定义组件才需要额外保证对应 key 存在。
extension TColors on TThemeData {
  // 功能色组----------------------------------------------------

  /// 主色阶；默认分别引用同级品牌色阶。
  Color get primaryColor1 => colorMap['primaryColor1'] ?? brandColor1;

  /// 主色第 2 级色阶；未配置时使用 [brandColor2]。
  Color get primaryColor2 => colorMap['primaryColor2'] ?? brandColor2;

  /// 主色第 3 级色阶；未配置时使用 [brandColor3]。
  Color get primaryColor3 => colorMap['primaryColor3'] ?? brandColor3;

  /// 主色第 4 级色阶；未配置时使用 [brandColor4]。
  Color get primaryColor4 => colorMap['primaryColor4'] ?? brandColor4;

  /// 主色第 5 级色阶；未配置时使用 [brandColor5]。
  Color get primaryColor5 => colorMap['primaryColor5'] ?? brandColor5;

  /// 主色第 6 级色阶；未配置时使用 [brandColor6]。
  Color get primaryColor6 => colorMap['primaryColor6'] ?? brandColor6;

  /// 主色第 7 级色阶；未配置时使用 [brandColor7]。
  Color get primaryColor7 => colorMap['primaryColor7'] ?? brandColor7;

  /// 主色第 8 级色阶；未配置时使用 [brandColor8]。
  Color get primaryColor8 => colorMap['primaryColor8'] ?? brandColor8;

  /// 主色第 9 级色阶；未配置时使用 [brandColor9]。
  Color get primaryColor9 => colorMap['primaryColor9'] ?? brandColor9;

  /// 主色第 10 级色阶；未配置时使用 [brandColor10]。
  Color get primaryColor10 => colorMap['primaryColor10'] ?? brandColor10;

  /// 未解析到同名 Token 时的回退色：#F2F3FF。
  Color get brandColor1 => colorMap['brandColor1'] ?? const Color(0xFFF2F3FF);

  /// 未解析到同名 Token 时的回退色：#D9E1FF。
  Color get brandColor2 =>
      colorMap['brandColor2'] ??
      const Color(0xFFD9E1FF); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#B5C7FF。
  Color get brandColor3 => colorMap['brandColor3'] ?? const Color(0xFFB5C7FF);

  /// 未解析到同名 Token 时的回退色：#8EABFF。
  Color get brandColor4 =>
      colorMap['brandColor4'] ??
      const Color(0xFF8EABFF); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#618DFF。
  Color get brandColor5 =>
      colorMap['brandColor5'] ??
      const Color(0xFF618DFF); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#366EF4。
  Color get brandColor6 => colorMap['brandColor6'] ?? const Color(0xFF366EF4);

  /// 未解析到同名 Token 时的回退色：#0052D9。
  Color get brandColor7 => colorMap['brandColor7'] ?? const Color(0xFF0052D9);

  /// 未解析到同名 Token 时的回退色：#003CAB。
  Color get brandColor8 => colorMap['brandColor8'] ?? const Color(0xFF003CAB);

  /// 未解析到同名 Token 时的回退色：#002A7C。
  Color get brandColor9 =>
      colorMap['brandColor9'] ??
      const Color(0xFF002A7C); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#001A57。
  Color get brandColor10 =>
      colorMap['brandColor10'] ??
      const Color(0xFF001A57); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#F2F3FF。
  Color get brandColorLight => colorMap['brandColorLight'] ?? brandColor1;

  /// 浅色品牌色点击态，默认使用品牌色阶 2。
  Color get brandColorLightActive =>
      colorMap['brandColorLightActive'] ?? brandColor2;

  /// 未解析到同名 Token 时的回退色：#F2F3FF。
  Color get brandColorFocus => colorMap['brandColorFocus'] ?? brandColor1;

  /// 未解析到同名 Token 时的回退色：#B5C7FF。
  Color get brandColorDisabled => colorMap['brandColorDisabled'] ?? brandColor3;

  /// 未解析到同名 Token 时的回退色：#0052D9。
  Color get brandColor => colorMap['brandColor'] ?? brandColor7;

  /// 未解析到同名 Token 时的回退色：#003CAB。
  Color get brandColorActive => colorMap['brandColorActive'] ?? brandColor8;

  // 错误色组----------------------------------------------------

  /// 未解析到同名 Token 时的回退色：#FFF0ED。
  Color get errorColor1 => colorMap['errorColor1'] ?? const Color(0xFFFFF0ED);

  /// 未解析到同名 Token 时的回退色：#FFD8D2。
  Color get errorColor2 =>
      colorMap['errorColor2'] ??
      const Color(0xFFFFD8D2); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#FFB9B0。
  Color get errorColor3 =>
      colorMap['errorColor3'] ??
      const Color(0xFFFFB9B0); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#FF9285。
  Color get errorColor4 =>
      colorMap['errorColor4'] ??
      const Color(0xFFFF9285); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#F6685D。
  Color get errorColor5 =>
      colorMap['errorColor5'] ??
      const Color(0xFFF6685D); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#D54941。
  Color get errorColor6 => colorMap['errorColor6'] ?? const Color(0xFFD54941);

  /// 未解析到同名 Token 时的回退色：#AD352F。
  Color get errorColor7 => colorMap['errorColor7'] ?? const Color(0xFFAD352F);

  /// 未解析到同名 Token 时的回退色：#881F1C。
  Color get errorColor8 =>
      colorMap['errorColor8'] ??
      const Color(0xFF881F1C); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#68070A。
  Color get errorColor9 =>
      colorMap['errorColor9'] ??
      const Color(0xFF68070A); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#490002。
  Color get errorColor10 =>
      colorMap['errorColor10'] ??
      const Color(0xFF490002); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#FFF0ED。
  Color get errorColorLight => colorMap['errorColorLight'] ?? errorColor1;

  /// 浅色错误色点击态，默认使用错误色阶 2。
  Color get errorColorLightActive =>
      colorMap['errorColorLightActive'] ?? errorColor2;

  /// 未解析到同名 Token 时的回退色：#FFD8D2。
  Color get errorColorFocus =>
      colorMap['errorColorFocus'] ?? errorColor2; // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#FFB9B0。
  Color get errorColorDisabled => colorMap['errorColorDisabled'] ?? errorColor3;

  /// 未解析到同名 Token 时的回退色：#D54941。
  Color get errorColor => colorMap['errorColor'] ?? errorColor6;

  /// 未解析到同名 Token 时的回退色：#AD352F。
  Color get errorColorActive => colorMap['errorColorActive'] ?? errorColor7;

  // 警告色组----------------------------------------------------

  /// 未解析到同名 Token 时的回退色：#FFF1E9。
  Color get warningColor1 =>
      colorMap['warningColor1'] ?? const Color(0xFFFFF1E9);

  /// 未解析到同名 Token 时的回退色：#FFD9C2。
  Color get warningColor2 =>
      colorMap['warningColor2'] ??
      const Color(0xFFFFD9C2); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#FFB98C。
  Color get warningColor3 =>
      colorMap['warningColor3'] ??
      const Color(0xFFFFB98C); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#FA9550。
  Color get warningColor4 =>
      colorMap['warningColor4'] ??
      const Color(0xFFFA9550); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#E37318。
  Color get warningColor5 =>
      colorMap['warningColor5'] ?? const Color(0xFFE37318);

  /// 未解析到同名 Token 时的回退色：#BE5A00。
  Color get warningColor6 =>
      colorMap['warningColor6'] ??
      const Color(0xFFBE5A00); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#954500。
  Color get warningColor7 =>
      colorMap['warningColor7'] ??
      const Color(0xFF954500); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#713300。
  Color get warningColor8 =>
      colorMap['warningColor8'] ??
      const Color(0xFF713300); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#532300。
  Color get warningColor9 =>
      colorMap['warningColor9'] ??
      const Color(0xFF532300); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#3B1700。
  Color get warningColor10 =>
      colorMap['warningColor10'] ??
      const Color(0xFF3B1700); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#FFF1E9。
  Color get warningColorLight => colorMap['warningColorLight'] ?? warningColor1;

  /// 浅色警告色点击态，默认使用警告色阶 2。
  Color get warningColorLightActive =>
      colorMap['warningColorLightActive'] ?? warningColor2;

  /// 未解析到同名 Token 时的回退色：#FFD9C2。
  Color get warningColorFocus =>
      colorMap['warningColorFocus'] ?? warningColor2; // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#FFB98C。
  Color get warningColorDisabled =>
      colorMap['warningColorDisabled'] ?? warningColor3; // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#E37318。
  Color get warningColor => colorMap['warningColor'] ?? warningColor5;

  /// 未解析到同名 Token 时的回退色：#BE5A00。
  Color get warningColorActive =>
      colorMap['warningColorActive'] ?? warningColor6; // coverage:ignore-line

  // 成功色组----------------------------------------------------

  /// 未解析到同名 Token 时的回退色：#E3F9E9。
  Color get successColor1 =>
      colorMap['successColor1'] ??
      const Color(0xFFE3F9E9); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#C6F3D7。
  Color get successColor2 =>
      colorMap['successColor2'] ??
      const Color(0xFFC6F3D7); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#92DAB2。
  Color get successColor3 =>
      colorMap['successColor3'] ??
      const Color(0xFF92DAB2); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#56C08D。
  Color get successColor4 =>
      colorMap['successColor4'] ??
      const Color(0xFF56C08D); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#2BA471。
  Color get successColor5 =>
      colorMap['successColor5'] ??
      const Color(0xFF2BA471); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#008858。
  Color get successColor6 =>
      colorMap['successColor6'] ??
      const Color(0xFF008858); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#006C45。
  Color get successColor7 =>
      colorMap['successColor7'] ??
      const Color(0xFF006C45); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#005334。
  Color get successColor8 =>
      colorMap['successColor8'] ??
      const Color(0xFF005334); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#003B23。
  Color get successColor9 =>
      colorMap['successColor9'] ??
      const Color(0xFF003B23); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#002515。
  Color get successColor10 =>
      colorMap['successColor10'] ??
      const Color(0xFF002515); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#E3F9E9。
  Color get successColorLight => colorMap['successColorLight'] ?? successColor1;

  /// 浅色成功色点击态，默认使用成功色阶 2。
  Color get successColorLightActive =>
      colorMap['successColorLightActive'] ?? successColor2;

  /// 未解析到同名 Token 时的回退色：#C6F3D7。
  Color get successColorFocus =>
      colorMap['successColorFocus'] ?? successColor2; // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#92DAB2。
  Color get successColorDisabled =>
      colorMap['successColorDisabled'] ?? successColor3; // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#2BA471。
  Color get successColor => colorMap['successColor'] ?? successColor5;

  /// 未解析到同名 Token 时的回退色：#008858。
  Color get successColorActive =>
      colorMap['successColorActive'] ?? successColor6; // coverage:ignore-line

  // 文字色组----------------------------------------------------

  /// 未解析到同名 Token 时的回退色：#e6000000。
  Color get fontGray1 => colorMap['fontGray1'] ?? const Color(0xE6000000);

  /// 未解析到同名 Token 时的回退色：#99000000。
  Color get fontGray2 => colorMap['fontGray2'] ?? const Color(0x99000000);

  /// 未解析到同名 Token 时的回退色：#66000000。
  Color get fontGray3 => colorMap['fontGray3'] ?? const Color(0x66000000);

  /// 未解析到同名 Token 时的回退色：#42000000。
  Color get fontGray4 => colorMap['fontGray4'] ?? const Color(0x42000000);

  /// 未解析到同名 Token 时的回退色：#FFFFFFFF。
  Color get fontWhite1 => colorMap['fontWhite1'] ?? const Color(0xFFFFFFFF);

  /// 未解析到同名 Token 时的回退色：#8CFFFFFF。
  Color get fontWhite2 => colorMap['fontWhite2'] ?? const Color(0x8CFFFFFF);

  /// 未解析到同名 Token 时的回退色：#59FFFFFF。
  Color get fontWhite3 =>
      colorMap['fontWhite3'] ?? const Color(0x59FFFFFF); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#38FFFFFF。
  Color get fontWhite4 => colorMap['fontWhite4'] ?? const Color(0x38FFFFFF);

  // 中性面板色组----------------------------------------------------

  /// 未解析到同名 Token 时的回退色：#FFFFFF。
  Color get whiteColor1 => colorMap['whiteColor1'] ?? const Color(0xFFFFFFFF);

  /// 未解析到同名 Token 时的回退色：#F3F3F3。
  Color get grayColor1 => colorMap['grayColor1'] ?? const Color(0xFFF3F3F3);

  /// 未解析到同名 Token 时的回退色：#EEEEEE。
  Color get grayColor2 =>
      colorMap['grayColor2'] ?? const Color(0xFFEEEEEE); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#E8E8E8。
  Color get grayColor3 => colorMap['grayColor3'] ?? const Color(0xFFE8E8E8);

  /// 未解析到同名 Token 时的回退色：#DCDCDC。
  Color get grayColor4 => colorMap['grayColor4'] ?? const Color(0xFFDCDCDC);

  /// 未解析到同名 Token 时的回退色：#C5C5C5。
  Color get grayColor5 =>
      colorMap['grayColor5'] ?? const Color(0xFFC5C5C5); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#A6A6A6。
  Color get grayColor6 =>
      colorMap['grayColor6'] ?? const Color(0xFFA6A6A6); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#8B8B8B。
  Color get grayColor7 =>
      colorMap['grayColor7'] ?? const Color(0xFF8B8B8B); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#777777。
  Color get grayColor8 =>
      colorMap['grayColor8'] ?? const Color(0xFF777777); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#5E5E5E。
  Color get grayColor9 => colorMap['grayColor9'] ?? const Color(0xFF5E5E5E);

  /// 未解析到同名 Token 时的回退色：#4B4B4B。
  Color get grayColor10 =>
      colorMap['grayColor10'] ??
      const Color(0xFF4B4B4B); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#383838。
  Color get grayColor11 =>
      colorMap['grayColor11'] ??
      const Color(0xFF383838); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#2C2C2C。
  Color get grayColor12 =>
      colorMap['grayColor12'] ??
      const Color(0xFF2C2C2C); // coverage:ignore-line

  /// 未解析到同名 Token 时的回退色：#242424。
  Color get grayColor13 => colorMap['grayColor13'] ?? const Color(0xFF242424);

  /// 未解析到同名 Token 时的回退色：#181818。
  Color get grayColor14 => colorMap['grayColor14'] ?? const Color(0xFF181818);

  // 组件颜色配置----------------------------------------------------

  /// 页面背景色；优先同名 Token，未解析到时回退 grayColor1。
  Color get bgColorPage => colorMap['bgColorPage'] ?? grayColor1;

  /// 容器背景色；浅色默认引用 [fontWhite1]。
  Color get bgColorContainer => colorMap['bgColorContainer'] ?? fontWhite1;

  /// 容器背景的按压态颜色；优先读取同名颜色 Token，否则使用内置回退色。
  Color get bgColorContainerActive =>
      colorMap['bgColorContainerActive'] ?? grayColor3;

  /// 次级容器背景色；优先读取同名颜色 Token，否则使用内置回退色。
  Color get bgColorSecondaryContainer =>
      colorMap['bgColorSecondaryContainer'] ?? grayColor1;

  /// 次级容器背景的按压态颜色；优先读取同名颜色 Token，否则使用内置回退色。
  Color get bgColorSecondaryContainerActive =>
      colorMap['bgColorSecondaryContainerActive'] ?? grayColor4;

  /// 次要组件背景色，默认引用灰阶 4。
  Color get bgColorSecondaryComponent =>
      colorMap['bgColorSecondaryComponent'] ?? grayColor4;

  /// 次要组件激活背景色，默认引用灰阶 6。
  Color get bgColorSecondaryComponentActive =>
      colorMap['bgColorSecondaryComponentActive'] ?? grayColor6;

  /// 特殊组件背景色；暗色主题默认透明。
  Color get bgColorSpecialComponent =>
      colorMap['bgColorSpecialComponent'] ?? whiteColor1;

  /// 组件默认背景色；优先读取同名颜色 Token，否则使用内置回退色。
  Color get bgColorComponent => colorMap['bgColorComponent'] ?? grayColor3;

  /// 组件按压态背景色；优先读取同名颜色 Token，否则使用内置回退色。
  Color get bgColorComponentActive =>
      colorMap['bgColorComponentActive'] ?? grayColor6; // coverage:ignore-line

  /// 组件禁用态背景色；优先读取同名颜色 Token，否则使用内置回退色。
  Color get bgColorComponentDisabled =>
      colorMap['bgColorComponentDisabled'] ?? grayColor2;

  /// 组件分隔线颜色；优先读取同名颜色 Token，否则使用内置回退色。
  Color get componentStroke => colorMap['componentStroke'] ?? grayColor3;

  /// 组件边框颜色；优先读取同名颜色 Token，否则使用内置回退色。
  Color get componentBorder => colorMap['componentBorder'] ?? grayColor4;

  /// 一级分割线颜色，默认与 [componentStroke] 使用同一色阶。
  Color get borderLevel1Color =>
      colorMap['borderLevel1Color'] ?? componentStroke;

  /// 二级边框颜色，默认与 [componentBorder] 使用同一色阶。
  Color get borderLevel2Color =>
      colorMap['borderLevel2Color'] ?? componentBorder;

  // 文字颜色配置----------------------------------------------------

  /// 主要文字颜色；优先同名 Token，未解析到时回退 fontGray1。
  Color get textColorPrimary => colorMap['textColorPrimary'] ?? fontGray1;

  /// 次要文字颜色；优先读取同名颜色 Token，否则使用内置回退色。
  Color get textColorSecondary => colorMap['textColorSecondary'] ?? fontGray2;

  /// 占位文字颜色；优先读取同名颜色 Token，否则使用内置回退色。
  Color get textColorPlaceholder =>
      colorMap['textColorPlaceholder'] ?? fontGray3;

  /// 禁用文字颜色；优先读取同名颜色 Token，否则使用内置回退色。
  Color get textColorDisabled => colorMap['textColorDisabled'] ?? fontGray4;

  /// 反色文字颜色，默认引用 [fontWhite1]。
  Color get textColorAnti => colorMap['textColorAnti'] ?? fontWhite1;

  /// 品牌色填充上的文字颜色。
  ///
  /// 优先读取同名颜色 Token；未配置时，仅当品牌色为浅色（相对亮度大于 0.3，
  /// 例如生成器的黄色预设）且反色文字本身为浅色（相对亮度大于 0.5）时改用
  /// 深色 [fontGray1]，其余保持 [textColorAnti]。默认亮色/暗色主色以及显式配置
  /// 为深色的 [textColorAnti] 都不改变。
  Color get textColorOnBrand {
    final configured = colorMap['textColorOnBrand'];
    if (configured != null) {
      return configured;
    }
    final anti = textColorAnti;
    if (brandColor.computeLuminance() > 0.3 && anti.computeLuminance() > 0.5) {
      return fontGray1;
    }
    return anti;
  }

  /// 品牌文字颜色；优先读取同名颜色 Token，否则使用内置回退色。
  Color get textColorBrand =>
      colorMap['textColorBrand'] ?? brandColor; // coverage:ignore-line

  /// 链接文字颜色；优先读取同名颜色 Token，否则使用内置回退色。
  Color get textColorLink =>
      colorMap['textColorLink'] ?? brandColor; // coverage:ignore-line

  /// 弹层遮罩色。
  Color get maskActive => colorMap['maskActive'] ?? const Color(0x99000000);

  /// 禁用态遮罩色。
  Color get maskDisabled => colorMap['maskDisabled'] ?? const Color(0x99FFFFFF);

  /// 二维码等背景遮罩色。
  Color get maskBackground =>
      colorMap['maskBackground'] ?? const Color(0xF5FFFFFF);

  /// 表格专用阴影色。
  Color get tableShadowColor =>
      colorMap['tableShadowColor'] ?? const Color(0x14000000);

  /// 滚动条颜色。
  Color get scrollbarColor =>
      colorMap['scrollbarColor'] ?? const Color(0x1A000000);

  /// 滚动条悬停颜色。
  Color get scrollbarHoverColor =>
      colorMap['scrollbarHoverColor'] ?? const Color(0x4D000000);

  /// 滚动条轨道颜色。
  Color get scrollTrackColor =>
      colorMap['scrollTrackColor'] ?? const Color(0xFFFFFFFF);
}
