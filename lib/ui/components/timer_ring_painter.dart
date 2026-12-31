import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/scare_mark.dart';
import 'package:scaredy_cat/ui/components/ring_geometry.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_timer_colors.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// The timer ring: a faint track, a gradient arc clockwise from the top with
/// round caps, a line across it at each of [marks], and a dot at the arc's tip
/// when [geometry] has one. All of it scales with the box, like an SVG view
/// box.
class TimerRingPainter extends CustomPainter {
  /// [progress] outside 0 to 1 is clamped.
  TimerRingPainter({
    required double progress,
    required this.isImminent,
    this.geometry = RingGeometry.timer,
    this.marks = const [],
  }) : progress = progress.clamp(0, 1).toDouble();

  final double progress;
  final bool isImminent;
  final RingGeometry geometry;
  final List<ScareMark> marks;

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
    for (final mark in marks) {
      _paintMark(canvas, circle, mark, scale);
    }
    if (geometry.dotRadius case final dotRadius?) {
      final dot = Paint()..color = dotColor;
      canvas.drawCircle(dotCenter(circle), dotRadius * scale, dot);
    }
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

  void _paintMark(Canvas canvas, Rect circle, ScareMark mark, double scale) {
    final size = _markSize(mark.type) * scale;
    final center = _pointOn(circle, mark.position);
    final toOuterEnd = _direction(mark.position) * (size.height / 2);
    canvas.drawLine(
      center - toOuterEnd,
      center + toOuterEnd,
      Paint()
        ..color = AppTimerColors.mark
        ..strokeWidth = size.width,
    );
  }

  /// An unknown type is drawn like a major one, because it might be major.
  static Size _markSize(JumpScareType type) => switch (type) {
    JumpScareType.major || JumpScareType.unknown => AppTimerLayout.majorMark,
    JumpScareType.minor => AppTimerLayout.minorMark,
  };

  /// Where the dot sits on [circle]: at the top at 0 and 1.
  Offset dotCenter(Rect circle) => _pointOn(circle, progress);

  static Offset _pointOn(Rect circle, double position) =>
      circle.center + _direction(position) * (circle.width / 2);

  /// From the ring's center toward [position], 0 to 1 clockwise from the top,
  /// with a length of 1.
  static Offset _direction(double position) =>
      Offset.fromDirection(_top + 2 * pi * position);

  @override
  bool shouldRepaint(TimerRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.isImminent != isImminent ||
      oldDelegate.geometry != geometry ||
      !listEquals(oldDelegate.marks, marks);
}
