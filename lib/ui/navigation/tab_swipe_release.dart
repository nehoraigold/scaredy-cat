import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// Which tab a released swipe settles on.
abstract final class TabSwipeRelease {
  /// [position] is the page position at release (0 = first tab), [from] the
  /// selected tab before the drag, [velocity] in dp/s toward higher indexes
  /// (already flipped for RTL). The result is always in 0..count-1.
  static int settleOn({
    required int from,
    required double position,
    required double velocity,
    required int count,
  }) => _target(from, position, velocity).clamp(0, count - 1);

  static int _target(int from, double position, double velocity) {
    if (velocity.abs() >= AppSizes.tabSwipeFlingVelocity) {
      return velocity > 0 ? from + 1 : from - 1;
    }
    final moved = position - from;
    if (moved.abs() < AppSizes.tabSwipeCommit) return from;
    return moved > 0 ? from + 1 : from - 1;
  }
}
