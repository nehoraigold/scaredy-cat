import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/playback/scare_mark.dart';
import 'package:scaredy_cat/ui/components/timer/ring_geometry.dart';
import 'package:scaredy_cat/ui/components/timer/ring_turns.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_timer_colors.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// The timer ring: a faint track, a gradient arc clockwise from the top with
/// round caps, a line across it at each of [marks], and a dot at the arc's tip
/// with a halo and a rim, each when [geometry] has one. All of it scales with
/// the box, like an SVG view box.
class TimerRingPainter extends CustomPainter {
  /// [progress] outside 0 to 1 is clamped.
  TimerRingPainter({
    required double progress,
    required this.isImminent,
    this.geometry = RingGeometry.timer,
    this.marks = const [],
    this.haloOpacity = 0,
  }) : progress = progress.clamp(0, 1).toDouble();

  final double progress;
  final bool isImminent;
  final RingGeometry geometry;
  final List<ScareMark> marks;

  /// From 0, no halo, to 1.
  final double haloOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = geometry.scaleIn(size);
    final circle = geometry.circleIn(Offset.zero & size);
    Paint stroke() => _stroke(geometry.stroke * scale);
    canvas.drawCircle(circle.center, circle.width / 2, stroke()..color = track);
    if (progress > 0) _paintArc(canvas, circle, stroke());
    for (final mark in marks) {
      _paintMark(canvas, circle, mark, scale);
    }
    _paintDot(canvas, dotCenter(circle), scale);
  }

  Color get track => AppTimerColors.track;

  Color get dotColor =>
      isImminent ? AppTimerColors.dotImminent : AppTimerColors.dot;

  static Paint _stroke(double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width;

  /// The SVG rotates the circle, and its bounding-box gradient with it, so
  /// the gradient is laid out in the same rotated canvas.
  void _paintArc(Canvas canvas, Rect circle, Paint stroke) {
    final center = circle.center;
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(RingTurns.top)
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
    final center = RingGeometry.pointOn(circle, mark.position);
    final toOuterEnd = RingTurns.direction(mark.position) * (size.height / 2);
    canvas.drawLine(
      center - toOuterEnd,
      center + toOuterEnd,
      Paint()
        ..color = AppTimerColors.mark
        ..strokeWidth = size.width,
    );
  }

  void _paintDot(Canvas canvas, Offset center, double scale) {
    final RingGeometry(:dotRadius, :dotRim, :haloRadius) = geometry;
    if (dotRadius == null) return;
    if (haloRadius != null && haloOpacity > 0) {
      canvas.drawCircle(center, haloRadius * scale, Paint()..color = _halo);
    }
    canvas.drawCircle(center, dotRadius * scale, Paint()..color = dotColor);
    if (dotRim != null) {
      final rim = _stroke(dotRim * scale)..color = AppTimerColors.knobRim;
      canvas.drawCircle(center, dotRadius * scale, rim);
    }
  }

  Color get _halo {
    const color = AppTimerColors.knobHalo;
    return color.withValues(alpha: color.a * haloOpacity);
  }

  /// An unknown type is drawn like a major one, because it might be major.
  static Size _markSize(JumpScareType type) => switch (type) {
    JumpScareType.major || JumpScareType.unknown => AppTimerLayout.majorMark,
    JumpScareType.minor => AppTimerLayout.minorMark,
  };

  /// Where the dot sits on [circle]: at the top at 0 and 1.
  Offset dotCenter(Rect circle) => RingGeometry.pointOn(circle, progress);

  @override
  bool shouldRepaint(TimerRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.isImminent != isImminent ||
      oldDelegate.geometry != geometry ||
      oldDelegate.haloOpacity != haloOpacity ||
      !listEquals(oldDelegate.marks, marks);
}
