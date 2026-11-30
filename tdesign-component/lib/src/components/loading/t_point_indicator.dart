/*
 * Created by haozhicao@tencent.com on 6/28/22.
 * t_point_indicator.dart
 * 
 */

import 'dart:math' as math;
import 'package:flutter/material.dart';

/// 点状弹跳加载指示器。
class TPointBounceIndicator extends StatefulWidget {
  const TPointBounceIndicator({
    super.key,
    this.color,
    this.size = 20.0,
    this.duration = 1400,
    this.controller,
  });

  final Color? color;
  final double size;
  final int duration;
  final AnimationController? controller;

  @override
  // ignore: library_private_types_in_public_api
  _TPointBounceIndicatorState createState() => _TPointBounceIndicatorState();
}

class _TPointBounceIndicatorState extends State<TPointBounceIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller =
        (widget.controller ??
              AnimationController(
                vsync: this,
                duration: Duration(milliseconds: widget.duration),
              ))
          ..repeat();
  }

  @override
  void didUpdateWidget(covariant TPointBounceIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration) {
      _controller.duration = Duration(milliseconds: widget.duration);
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox.fromSize(
        size: Size.square(widget.size),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(3, (i) {
            return ScaleTransition(
              scale: DelayTween(
                begin: 0.0,
                end: 1.0,
                delay: i * .2,
              ).animate(_controller),
              child: SizedBox.fromSize(
                size: Size.square(widget.size * 0.2),
                child: _itemBuilder(i),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _itemBuilder(int index) {
    return DecoratedBox(
      decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
    );
  }
}

class DelayTween extends Tween<double> {
  DelayTween({super.begin, super.end, required this.delay});

  final double delay;

  @override
  double lerp(double t) =>
      super.lerp((math.sin((t - delay) * 2 * math.pi) + 1) / 2);

  @override
  double evaluate(Animation<double> animation) => lerp(animation.value);
}
