/// Whether releasing a back swipe pops the screen or puts it back.
abstract final class BackSwipeRelease {
  // Both match iOS, as Cupertino's back gesture does: a fling of a screen
  // width per second decides by its direction whatever the distance, and
  // otherwise the release pops only past halfway.
  static const _flingWidthsPerSecond = 1.0;
  static const _popBelowProgress = 0.5;

  /// [progress] is how much of the screen is still shown, 1 to 0, and
  /// [velocity] is in screen widths per second, positive toward the end edge.
  static bool pops({required double progress, required double velocity}) =>
      velocity.abs() >= _flingWidthsPerSecond
      ? velocity > 0
      : progress < _popBelowProgress;
}
