import 'package:scaredy_cat/domain/playback/movie_end.dart';

/// What the timer may reveal about the jump scares.
final class TimerVisibility {
  const TimerVisibility({
    required this.showsCountdown,
    required this.showsIntensity,
    required this.showsDescription,
    required this.showsScareTimes,
    required this.showsNextScareWhileHeld,
  });

  final bool showsCountdown;
  final bool showsIntensity;
  final bool showsDescription;

  /// Whether the ring may show when scares fall and how many are ahead.
  final bool showsScareTimes;

  /// Whether the next scare may show while the viewer drags the time. It would
  /// let them search the movie for its scares.
  final bool showsNextScareWhileHeld;

  /// What shows while the viewer drags the time.
  TimerVisibility get whileHeld => showsNextScareWhileHeld
      ? this
      : TimerVisibility(
          showsCountdown: false,
          showsIntensity: false,
          showsDescription: false,
          showsScareTimes: showsScareTimes,
          showsNextScareWhileHeld: false,
        );

  /// Whether the viewer may learn where the ring ends. Without a runtime it
  /// ends at the last scare, so that would show when the scare is.
  bool showsRingEnd(MovieEnd end) => showsScareTimes || end.time != null;
}
