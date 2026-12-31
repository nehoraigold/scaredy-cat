import 'package:scaredy_cat/application/playback/playback_phase.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/formatting/durations/describe_duration.dart';

/// The words the timer shows above its value, one per [PlaybackPhase], and
/// the countdown in words. Under [ScareFilter.majorOnly] they say "major", so
/// nobody reads the countdown as the next scare of any kind. They never say
/// which scares were skipped.
abstract final class PlaybackPhaseLabel {
  static const next = 'Next scare in';
  static const nextMajor = 'Next major scare in';
  static const imminent = 'Jump scare now';
  static const noMore = 'No more warnings';
  static const paused = 'Paused';
  static const finished = 'The movie is over';

  static String of(PlaybackPhase phase, {required ScareFilter scareFilter}) =>
      switch (phase) {
        PlaybackPhase.notStarted ||
        PlaybackPhase.counting => switch (scareFilter) {
          ScareFilter.all => next,
          ScareFilter.majorOnly => nextMajor,
        },
        PlaybackPhase.imminent => imminent,
        PlaybackPhase.noMoreWarnings => noMore,
        PlaybackPhase.paused => paused,
        PlaybackPhase.finished => finished,
      };

  /// "42 seconds to the next scare", or "… next major scare".
  static String countdown(
    Duration remaining, {
    required ScareFilter scareFilter,
  }) => '${describeDuration(remaining)} to the next ${_scare(scareFilter)}';

  static String _scare(ScareFilter scareFilter) => switch (scareFilter) {
    ScareFilter.all => 'scare',
    ScareFilter.majorOnly => 'major scare',
  };
}
