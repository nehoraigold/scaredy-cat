/// The time left until a jump scare, and whether it is close enough to warn.
final class ScareCountdown {
  /// [remaining] is rounded *up* to whole seconds and never below zero, so the
  /// display reads 00:01 until the scare fires, then moves on to the next one.
  ScareCountdown.until(Duration scareTime, {required Duration elapsed})
    : remaining = _wholeSecondsUp(scareTime - elapsed);

  static const imminentWithin = Duration(seconds: 10);

  final Duration remaining;

  bool get isImminent => remaining < imminentWithin;

  static Duration _wholeSecondsUp(Duration timeLeft) {
    if (timeLeft <= Duration.zero) return Duration.zero;
    const perSecond = Duration.microsecondsPerSecond;
    final wholeSeconds = (timeLeft.inMicroseconds + perSecond - 1) ~/ perSecond;
    return Duration(seconds: wholeSeconds);
  }
}
