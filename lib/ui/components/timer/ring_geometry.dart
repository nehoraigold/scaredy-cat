import 'dart:ui';

import 'package:scaredy_cat/ui/components/timer/ring_turns.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';
import 'package:scaredy_cat/ui/theme/app_warning_test_layout.dart';

/// A progress ring's shape on its square view box: the radius to the middle
/// of its stroke, the stroke, and the dot at the arc's tip, if it has one.
/// A box of another size scales all of them, like an SVG view box.
final class RingGeometry {
  const RingGeometry({
    required this.viewBox,
    required this.radius,
    required this.stroke,
    this.dotRadius,
    this.dotRim,
    this.haloRadius,
  });

  /// The timer's ring, with the dot at its tip.
  static const timer = RingGeometry(
    viewBox: AppSizes.timerRing,
    radius: AppSizes.timerRingRadius,
    stroke: AppSizes.timerRingStroke,
    dotRadius: AppSizes.timerDotRadius,
  );

  /// The timer's ring while its dot can be dragged: a knob, with a halo while
  /// it's held.
  static const timerWithKnob = RingGeometry(
    viewBox: AppSizes.timerRing,
    radius: AppSizes.timerRingRadius,
    stroke: AppSizes.timerRingStroke,
    dotRadius: AppTimerLayout.knobRadius,
    dotRim: AppTimerLayout.knobRim,
    haloRadius: AppTimerLayout.knobHalo,
  );

  /// The warning test's countdown ring, with no dot.
  static const warningTest = RingGeometry(
    viewBox: AppWarningTestLayout.ring,
    radius: AppWarningTestLayout.ringRadius,
    stroke: AppWarningTestLayout.ringStroke,
  );

  final double viewBox;
  final double radius;
  final double stroke;

  /// Null draws no dot.
  final double? dotRadius;

  /// The width of the stroke centered on the dot's edge. Null draws none.
  final double? dotRim;

  /// Null draws no halo round the dot.
  final double? haloRadius;

  /// How much a ring in a box of [size] is scaled.
  double scaleIn(Size size) => size.shortestSide / viewBox;

  /// The circle through the middle of the stroke, for a ring in [box].
  Rect circleIn(Rect box) =>
      Rect.fromCircle(center: box.center, radius: radius * scaleIn(box.size));

  /// The point on [circle] at [position], 0 to 1 clockwise from the top.
  static Offset pointOn(Rect circle, double position) =>
      circle.center + RingTurns.direction(position) * (circle.width / 2);
}
