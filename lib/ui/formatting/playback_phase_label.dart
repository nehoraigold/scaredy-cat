import 'package:scaredy_cat/application/playback_phase.dart';

/// The words the timer shows above its value, one per [PlaybackPhase].
abstract final class PlaybackPhaseLabel {
  static const next = 'Next scare in';
  static const imminent = 'Jump scare now';
  static const noMore = 'No more warnings';
  static const paused = 'Paused';
  static const finished = 'The movie is over';

  static String of(PlaybackPhase phase) => switch (phase) {
    PlaybackPhase.notStarted || PlaybackPhase.counting => next,
    PlaybackPhase.imminent => imminent,
    PlaybackPhase.noMoreWarnings => noMore,
    PlaybackPhase.paused => paused,
    PlaybackPhase.finished => finished,
  };
}
