/*
 * Created by haozhicao@tencent.com on 6/28/22.
 * t_circle_indicator.dart
 * 
 */

import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import '../../theme/t_colors.dart';
import '../../theme/t_theme.dart';

/// 环形加载指示器。
class TCircleIndicator extends StatefulWidget {
  const TCircleIndicator({
    super.key,
    this.color,
    this.size = 20.0,
    this.lineWidth = 3.0,
    this.duration = 1000,
  });

  final Color? color;
  final double size;
  final double lineWidth;
  final int duration;

  @override
  // ignore: library_private_types_in_public_api
  _TCircleIndicatorState createState() => _TCircleIndicatorState();
}

class _TCircleIndicatorState extends State<TCircleIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late CurvedAnimation _curve;
  late Animation<double> _animation1;

  @override
  void initState() {
    super.initState();

    _controller =
        AnimationController(
            vsync: this,
            duration: Duration(milliseconds: widget.duration),
          )
          ..addListener(() => setState(() {}))
          ..repeat();
    _curve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 1.0, curve: Curves.linear),
    );
    _animation1 = Tween<double>(begin: 0.0, end: 1.0).animate(_curve);
  }

  @override
  void didUpdateWidget(covariant TCircleIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration) {
      _controller.duration = Duration(milliseconds: widget.duration);
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var value = (_animation1.value) * 2 * pi;
    var paintColor = widget.color ?? context.tTheme.brandColor;
    return Transform(
      transform: Matrix4.identity()..rotateZ(value),
      alignment: FractionalOffset.center,
      child: SizedBox.fromSize(
        size: Size.square(widget.size),
        child: CustomPaint(
          painter: _CirclePaint(color: paintColor, width: widget.lineWidth),
        ),
      ),
    );
  }
}

class _CirclePaint extends CustomPainter {
  final Color color;
  final double width;

  _CirclePaint({required this.color, required this.width});

  final _paint = Paint()..style = PaintingStyle.stroke;

  @override
  void paint(Canvas canvas, Size size) {
    var minLength = min(size.width, size.height);
    _paint.strokeWidth = width;
    _paint.shader = ui.Gradient.sweep(Offset(size.width / 2, size.height / 2), [
      color.withAlpha(1),
      color,
    ]);
    if (minLength == size.width) {
      // strokeWidth是居中位置的，需要减去width/2，使其向内绘制
      canvas.drawArc(
        Rect.fromLTWH(
          width / 2,
          (size.height - size.width) / 2 + width / 2,
          size.width - width,
          size.width - width,
        ),
        0,
        pi * 2,
        false,
        _paint,
      );
    } else {
      canvas.drawArc(
        Rect.fromLTWH(
          (size.width - size.height) / 2 + width / 2,
          width / 2,
          size.height - width,
          size.height - width,
        ),
        0,
        pi * 2,
        false,
        _paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return true;
  }
}
