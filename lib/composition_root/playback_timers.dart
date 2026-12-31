import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/playback/session_auto_end.dart';
import 'package:scaredy_cat/domain/playback/one_shot_timer.dart';
import 'package:scaredy_cat/domain/playback/playback_clock.dart';

/// What playback measures time with.
final class PlaybackTimers {
  const PlaybackTimers({
    required this.createClock,
    required this.createAutoEndTimer,
  });

  /// A factory rather than an instance: [PlaybackController] disposes the
  /// clock it owns, so a remounted app must hand it a fresh one.
  final PlaybackClock Function() createClock;

  /// A factory, like [createClock]: [SessionAutoEnd] cancels it.
  final OneShotTimer Function() createAutoEndTimer;
}
