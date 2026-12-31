/// What the timer may reveal about the jump scares.
final class TimerVisibility {
  const TimerVisibility({
    required this.showsCountdown,
    required this.showsIntensity,
    required this.showsDescription,
    required this.showsScareTimes,
  });

  final bool showsCountdown;
  final bool showsIntensity;
  final bool showsDescription;

  /// Whether the ring may show when scares fall and how many are ahead.
  final bool showsScareTimes;
}
