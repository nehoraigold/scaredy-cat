import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/playback/scare_countdown.dart';

/// What the timer reads with playback at one position.
final class TimerReading {
  const TimerReading({
    required this.elapsed,
    required this.progress,
    required this.nextJumpScare,
    required this.countdown,
    required this.jumpScaresAhead,
    required this.isMovieOver,
  });

  /// Whole seconds, for display.
  final Duration elapsed;

  /// From 0 to 1.
  final double progress;

  /// Null when no jump scare that warns is left, and [countdown] with it.
  final JumpScare? nextJumpScare;
  final ScareCountdown? countdown;
  final int jumpScaresAhead;

  /// Whether the position is at the end of a movie whose end is known.
  final bool isMovieOver;
}
