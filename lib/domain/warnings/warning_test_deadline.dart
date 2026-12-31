/// When a sent test is due, and what that means at a given moment.
final class WarningTestDeadline {
  const WarningTestDeadline(this.dueAt);

  final DateTime dueAt;

  /// Whole seconds until [dueAt], rounded up and never below 0.
  int secondsLeft(DateTime now) {
    final left = dueAt.difference(now);
    if (left <= Duration.zero) return 0;
    return (left.inMicroseconds / Duration.microsecondsPerSecond).ceil();
  }

  bool hasPassed(DateTime now) => !now.isBefore(dueAt);

  bool isWithin(Duration lead, DateTime now) =>
      !now.isBefore(dueAt.subtract(lead));
}
