import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:meta/meta.dart';

import 't_text.dart';
import 't_text_resolve.dart';
import 't_text_theme_data.dart';

/// Uses native line metrics for a component-owned plain text slot. Caller-supplied
/// paragraph metrics and custom content retain their original layout.
@internal
class TTextLabelSlot extends StatelessWidget {
  const TTextLabelSlot({
    required this.child,
    this.preserveMetrics = false,
    this.singleLine = false,
    super.key,
  });

  final Widget child;
  final bool preserveMetrics;
  final bool singleLine;

  /// Natural typographic envelope for direct Text/TText content. Unknown widgets
  /// retain caller-owned layout. No scaler substitution or glyph-specific offsets.
  static Size? naturalSize(
    BuildContext context,
    Widget child, {
    required TextStyle defaults,
    int? maxLines,
  }) {
    final Text raw;
    TextStyle? configured;
    var style = TTextResolve.resolve(context: context, style: defaults);
    if (child.runtimeType == TText && (child as TText).data != null) {
      final text = child;
      raw = text.getRawText(context: context);
      configured = text.style;
      if (text.font != null) {
        style = style.merge(
          TextStyle(
            fontSize: text.font!.size,
            height: text.font!.height,
            fontWeight: text.font!.fontWeight,
          ),
        );
      }
      style = style.merge(configured);
    } else if (child.runtimeType == Text && (child as Text).data != null) {
      raw = child;
      configured = raw.style;
      style = style.merge(configured);
    } else {
      return null;
    }
    if (MediaQuery.boldTextOf(context)) {
      style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final inherited = DefaultTextStyle.of(context);
    final painter = TextPainter(
      text: TextSpan(text: raw.data, style: style),
      strutStyle: raw.strutStyle,
      textHeightBehavior:
          raw.textHeightBehavior ??
          inherited.textHeightBehavior ??
          DefaultTextHeightBehavior.maybeOf(context),
      textScaler: raw.textScaler ?? MediaQuery.textScalerOf(context),
      textDirection: raw.textDirection ?? Directionality.of(context),
      textAlign: raw.textAlign ?? inherited.textAlign ?? TextAlign.start,
      locale: raw.locale ?? Localizations.maybeLocaleOf(context),
      maxLines: raw.maxLines ?? maxLines ?? inherited.maxLines,
      textWidthBasis: raw.textWidthBasis ?? inherited.textWidthBasis,
    )..layout();
    var width = painter.width;
    var height = painter.height;
    void includeRuns() {
      width = math.max(width, painter.width);
      height = math.max(height, painter.height);
      for (final box in painter.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: raw.data!.length),
      )) {
        final r = box.toRect();
        width = math.max(
          width,
          2 *
              math.max(
                (r.left - painter.width / 2).abs(),
                (r.right - painter.width / 2).abs(),
              ),
        );
        height = math.max(
          height,
          2 *
              math.max(
                (r.top - painter.height / 2).abs(),
                (r.bottom - painter.height / 2).abs(),
              ),
        );
      }
    }

    try {
      includeRuns();
      // Also reserve the centered native line used by the slot. Keeping the
      // original envelope covers explicit metrics and fallback-font line growth.
      if (style.leadingDistribution == null && style.height != null) {
        final aligned = style.copyWith(
          leadingDistribution: TextLeadingDistribution.even,
        );
        final strut = TTextResolve.singleLineStrut(
          context: context,
          resolvedStyle: aligned,
          configuredStyle: configured,
          strutStyle: raw.strutStyle,
          textHeightBehavior: raw.textHeightBehavior,
        );
        painter
          ..text = TextSpan(text: raw.data, style: aligned)
          ..strutStyle = strut
          ..layout();
        includeRuns();
      }
      return Size(width, height);
    } finally {
      painter.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (preserveMetrics) {
      return child;
    }
    final Text raw;
    final TextStyle? configured;
    if (child.runtimeType == TText && (child as TText).data != null) {
      final text = child as TText;
      if (text.font != null) {
        return child;
      }
      raw = text.getRawText(context: context);
      configured = text.style;
    } else if (child.runtimeType == Text && (child as Text).data != null) {
      raw = child as Text;
      configured = raw.style;
    } else {
      return child;
    }
    final inherited = DefaultTextStyle.of(context);
    final paragraphTheme = Theme.of(context).extension<TTextThemeData>();
    if (raw.data!.isEmpty ||
        raw.data!.contains(RegExp(r'[\r\n\u2028\u2029]')) ||
        raw.strutStyle != null ||
        paragraphTheme?.strutStyle != null ||
        paragraphTheme?.textHeightBehavior != null ||
        raw.textHeightBehavior != null ||
        inherited.textHeightBehavior != null ||
        DefaultTextHeightBehavior.maybeOf(context) != null ||
        configured?.fontSize != null ||
        configured?.height != null ||
        configured?.fontFamily != null ||
        configured?.fontFamilyFallback != null ||
        configured?.fontWeight != null ||
        configured?.fontStyle != null ||
        configured?.fontFeatures != null ||
        configured?.fontVariations != null ||
        configured?.leadingDistribution != null) {
      return child;
    }
    final resolved = raw.style?.inherit == false
        ? raw.style!
        : inherited.style.merge(raw.style);
    if (resolved.height == null || resolved.leadingDistribution != null) {
      return child;
    }
    final style =
        (MediaQuery.boldTextOf(context)
                ? resolved.merge(const TextStyle(fontWeight: FontWeight.bold))
                : resolved)
            .copyWith(leadingDistribution: TextLeadingDistribution.even);
    final strut = TTextResolve.singleLineStrut(
      context: context,
      resolvedStyle: style,
      configuredStyle: configured,
    );
    if (strut == null) {
      return child;
    }
    final preservesHeight = _preservesLineHeight(
      context,
      raw,
      resolved,
      style,
      strut,
    );
    Widget label() {
      if (child is TText) {
        final text = child as TText;
        return TText(
          text.data!,
          key: text.key,
          style: style,
          strutStyle: strut,
          textAlign: text.textAlign,
          textDirection: text.textDirection,
          locale: text.locale,
          softWrap: text.softWrap ?? (singleLine ? false : null),
          overflow: text.overflow,
          textScaler: text.textScaler,
          maxLines: text.maxLines ?? (singleLine ? 1 : null),
          semanticsLabel: text.semanticsLabel,
          semanticsIdentifier: text.semanticsIdentifier,
          textWidthBasis: text.textWidthBasis,
          textHeightBehavior: text.textHeightBehavior,
          selectionColor: text.selectionColor,
        );
      } else {
        return Text(
          raw.data!,
          key: raw.key,
          style: style,
          strutStyle: strut,
          textAlign: raw.textAlign,
          textDirection: raw.textDirection,
          locale: raw.locale,
          softWrap: raw.softWrap ?? (singleLine ? false : null),
          overflow: raw.overflow,
          textScaler: raw.textScaler,
          maxLines: raw.maxLines ?? (singleLine ? 1 : null),
          semanticsLabel: raw.semanticsLabel,
          semanticsIdentifier: raw.semanticsIdentifier,
          textWidthBasis: raw.textWidthBasis,
          textHeightBehavior: raw.textHeightBehavior,
          selectionColor: raw.selectionColor,
        );
      }
    }

    return preservesHeight
        ? label()
        : _TTextLabelFrame(text: raw, originalStyle: resolved, child: label());
  }

  // Keep the direct native path when no extra fallback-font space is needed.
  bool _preservesLineHeight(
    BuildContext context,
    Text text,
    TextStyle original,
    TextStyle aligned,
    StrutStyle strut,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text.data,
        style: MediaQuery.boldTextOf(context)
            ? original.merge(const TextStyle(fontWeight: FontWeight.bold))
            : original,
      ),
      textDirection: text.textDirection ?? Directionality.of(context),
      textScaler: text.textScaler ?? MediaQuery.textScalerOf(context),
      locale: text.locale ?? Localizations.maybeLocaleOf(context),
    );
    try {
      painter.layout();
      if (painter.computeLineMetrics().length != 1) {
        return false;
      }
      final height = painter.height;
      final lineHeight = painter.computeLineMetrics().single.height;
      painter
        ..text = TextSpan(text: text.data, style: aligned)
        ..strutStyle = strut
        ..layout();
      return painter.computeLineMetrics().length == 1 &&
          (painter.height - height).abs() < 0.001 &&
          (painter.computeLineMetrics().single.height - lineHeight).abs() <
              0.001;
    } finally {
      painter.dispose();
    }
  }
}

/// Keeps the original paragraph's layout space while the child uses the same
/// native line grid as owned Tabs labels. No glyph-specific metrics or painting.
class _TTextLabelFrame extends SingleChildRenderObjectWidget {
  const _TTextLabelFrame({
    required this.text,
    required this.originalStyle,
    required super.child,
  });

  final Text text;
  final TextStyle originalStyle;

  TextPainter _painter(BuildContext context) {
    final inherited = DefaultTextStyle.of(context);
    final overflow =
        text.overflow ?? originalStyle.overflow ?? inherited.overflow;
    return TextPainter(
      text: TextSpan(
        text: text.data,
        style: MediaQuery.boldTextOf(context)
            ? originalStyle.merge(const TextStyle(fontWeight: FontWeight.bold))
            : originalStyle,
      ),
      textDirection: text.textDirection ?? Directionality.of(context),
      textAlign: text.textAlign ?? inherited.textAlign ?? TextAlign.start,
      textScaler: text.textScaler ?? MediaQuery.textScalerOf(context),
      locale: text.locale ?? Localizations.maybeLocaleOf(context),
      maxLines: text.maxLines ?? inherited.maxLines,
      ellipsis: overflow == TextOverflow.ellipsis ? '\u2026' : null,
      textWidthBasis: text.textWidthBasis ?? inherited.textWidthBasis,
    );
  }

  bool _boundedWidth(BuildContext context) =>
      (text.softWrap ?? DefaultTextStyle.of(context).softWrap) ||
      (text.overflow ??
              originalStyle.overflow ??
              DefaultTextStyle.of(context).overflow) ==
          TextOverflow.ellipsis;

  @override
  _RenderTTextLabelFrame createRenderObject(BuildContext context) =>
      _RenderTTextLabelFrame(_painter(context), _boundedWidth(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTTextLabelFrame renderObject,
  ) {
    renderObject.update(_painter(context), _boundedWidth(context));
  }
}

class _RenderTTextLabelFrame extends RenderShiftedBox {
  _RenderTTextLabelFrame(this._painter, this._boundedWidth) : super(null);

  TextPainter _painter;
  bool _boundedWidth;

  void update(TextPainter painter, bool boundedWidth) {
    _painter.dispose();
    _painter = painter;
    _boundedWidth = boundedWidth;
    markNeedsLayout();
  }

  void _measure(double minWidth, double maxWidth) {
    _painter.layout(
      minWidth: minWidth,
      maxWidth: _boundedWidth ? maxWidth : double.infinity,
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    _measure(0, double.infinity);
    return _painter.minIntrinsicWidth;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    _measure(0, double.infinity);
    return _painter.maxIntrinsicWidth;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    _measure(0, width);
    return _painter.height;
  }

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    _measure(constraints.minWidth, constraints.maxWidth);
    return constraints.constrain(_painter.size);
  }

  BoxConstraints _childConstraints(BoxConstraints constraints) =>
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) {
      return null;
    }
    final childConstraints = _childConstraints(constraints);
    final distance = child.getDryBaseline(childConstraints, baseline);
    if (distance == null) {
      return null;
    }
    return distance +
        (computeDryLayout(constraints).height -
                child.getDryLayout(childConstraints).height) /
            2;
  }

  @override
  void performLayout() {
    size = computeDryLayout(constraints);
    final child = this.child;
    if (child != null) {
      child.layout(_childConstraints(constraints), parentUsesSize: true);
      final parentData = child.parentData! as BoxParentData;
      parentData.offset = Alignment.center.alongOffset(
        size - child.size as Offset,
      );
    }
  }

  @override
  void dispose() {
    _painter.dispose();
    super.dispose();
  }
}
