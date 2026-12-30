import 'package:scaredy_cat/ui/theme/app_sizes.dart';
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
  });

  /// The timer's ring, with the dot at its tip.
  static const timer = RingGeometry(
    viewBox: AppSizes.timerRing,
    radius: AppSizes.timerRingRadius,
    stroke: AppSizes.timerRingStroke,
    dotRadius: AppSizes.timerDotRadius,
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
}
