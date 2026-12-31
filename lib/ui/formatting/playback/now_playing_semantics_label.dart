import 'package:scaredy_cat/application/playback/playback_phase.dart';
import 'package:scaredy_cat/domain/playback/scare_countdown.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/formatting/durations/describe_duration.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

/// What screen readers hear for the now-playing bar: the title, the phase
/// and, while counting down or paused, the time to the next jump scare in
/// words.
abstract final class NowPlayingSemanticsLabel {
  static String of({
    required String title,
    required PlaybackPhase phase,
    required ScareCountdown? countdown,
    required ScareFilter scareFilter,
  }) {
    final label = PlaybackPhaseLabel.of(phase, scareFilter: scareFilter);
    final showsTime =
        countdown != null &&
        (phase == PlaybackPhase.counting ||
            phase == PlaybackPhase.imminent ||
            phase == PlaybackPhase.paused);
    final state = showsTime
        ? '$label, ${describeDuration(countdown.remaining)}'
        : label;
    return 'Now playing: $title. $state. Opens the movie.';
  }
}
