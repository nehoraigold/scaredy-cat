import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/playback/scare_countdown.dart';

/// What the timer shows, derived in one place so every view of it agrees.
enum PlaybackPhase {
  notStarted,
  counting,
  imminent,
  noMoreWarnings,
  paused,
  finished;

  /// [countdown] is null when no jump scare is left.
  static PlaybackPhase of(PlaybackStatus status, ScareCountdown? countdown) =>
      switch ((status, countdown)) {
        (PlaybackStatus.finished, _) => finished,
        (PlaybackStatus.paused, _) => paused,
        (PlaybackStatus.notStarted, _) => notStarted,
        (_, null) => noMoreWarnings,
        (_, ScareCountdown(isImminent: true)) => imminent,
        _ => counting,
      };
}
