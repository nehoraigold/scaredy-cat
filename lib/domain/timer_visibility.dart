/// What the timer may reveal about the next jump scare.
final class TimerVisibility {
  const TimerVisibility({
    required this.showsCountdown,
    required this.showsIntensity,
    required this.showsDescription,
  });

  final bool showsCountdown;
  final bool showsIntensity;
  final bool showsDescription;
}
