import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/ring_geometry.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_timer_colors.dart';

/// The timer ring: a faint track, a gradient arc clockwise from the top with
/// round caps, and a dot at the arc's tip when [geometry] has one. Its
/// geometry scales with the box, like an SVG view box.
class TimerRingPainter extends CustomPainter {
  /// [progress] outside 0 to 1 is clamped.
  TimerRingPainter({
    required double progress,
    required this.isImminent,
    this.geometry = RingGeometry.timer,
  }) : progress = progress.clamp(0, 1).toDouble();

  final double progress;
  final bool isImminent;
  final RingGeometry geometry;

  static const _top = -pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / geometry.viewBox;
    final center = size.center(Offset.zero);
    final circle = Rect.fromCircle(
      center: center,
      radius: geometry.radius * scale,
    );
    Paint stroke() => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = geometry.stroke * scale;
    canvas.drawCircle(center, circle.width / 2, stroke()..color = track);
    if (progress > 0) _paintArc(canvas, circle, stroke());
    final dotRadius = geometry.dotRadius;
    if (dotRadius == null) return;
    canvas.drawCircle(
      dotCenter(circle),
      dotRadius * scale,
      Paint()..color = dotColor,
    );
  }

  Color get track => AppTimerColors.track;

  Color get dotColor =>
      isImminent ? AppTimerColors.dotImminent : AppTimerColors.dot;

  /// The SVG rotates the circle, and its bounding-box gradient with it, so
  /// the gradient is laid out in the same rotated canvas.
  void _paintArc(Canvas canvas, Rect circle, Paint stroke) {
    final center = circle.center;
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(_top)
      ..translate(-center.dx, -center.dy)
      ..drawArc(
        circle,
        0,
        2 * pi * progress,
        false,
        stroke
          ..strokeCap = StrokeCap.round
          ..shader = AppGradients.timerRing.createShader(circle),
      )
      ..restore();
  }

  /// Where the dot sits on [circle]: at the top at 0 and 1.
  Offset dotCenter(Rect circle) {
    final angle = _top + 2 * pi * progress;
    final radius = circle.width / 2;
    return circle.center + Offset(cos(angle), sin(angle)) * radius;
  }

  @override
  bool shouldRepaint(TimerRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.isImminent != isImminent ||
      oldDelegate.geometry != geometry;
}
