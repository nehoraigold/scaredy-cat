import 'dart:math';
import 'dart:ui';

import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Where the timer ring goes in the space between the header and the
/// controls: centered and as large as fits, but smaller or higher when the
/// details under it need the room.
final class TimerDialGeometry {
  const TimerDialGeometry._({
    required this.above,
    required this.ring,
    required this.below,
  });

  /// Fits the ring in [space], keeping [detailsHeight] free under it. What it
  /// keeps is whole pixels: a fraction too little would leave a hair to
  /// scroll, and so show the fade although everything fits.
  factory TimerDialGeometry.fit(Size space, {required double detailsHeight}) {
    final kept = max(_minGap, detailsHeight.ceilToDouble());
    final ring = min(
      space.width,
      (space.height - _minGap - kept).floorToDouble().clamp(
        AppSizes.timerRingMin,
        AppSizes.timerRing,
      ),
    );
    final free = space.height - ring;
    final above = max(_minGap, min(free / 2, (free - kept).floorToDouble()));
    return TimerDialGeometry._(
      above: above,
      ring: ring,
      below: max(0, space.height - (above + ring)),
    );
  }

  static const double _minGap = AppSpacing.md;

  /// The space over the ring.
  final double above;

  /// The side of the ring's square box.
  final double ring;

  /// What's left under the ring. Longer details scroll. It's 0 when the ring
  /// itself doesn't fit, so there's never empty space to scroll to.
  final double below;
}
