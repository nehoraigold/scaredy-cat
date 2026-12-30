import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/preferred_scare_warnings.dart';
import 'package:scaredy_cat/application/scare_filter_preference.dart';
import 'package:scaredy_cat/application/session_auto_end.dart';
import 'package:scaredy_cat/application/warning_lead_time_preference.dart';
import 'package:scaredy_cat/domain/jump_scare_alert.dart';
import 'package:scaredy_cat/domain/one_shot_timer.dart';
import 'package:scaredy_cat/domain/playback_clock.dart';

/// The [PlaybackController], the warnings it checks and the [SessionAutoEnd]
/// that follows it. They go below the [MovieSelection],
/// [WarningLeadTimePreference] and [ScareFilterPreference] providers they
/// read.
abstract final class PlaybackProviders {
  static List<SingleChildWidget> build({
    required PlaybackClock Function() createClock,
    required JumpScareAlert alert,
    required OneShotTimer Function() createAutoEndTimer,
  }) => [
    ChangeNotifierProvider(
      create: (context) => PlaybackController(
        selection: context.read<MovieSelection>(),
        clock: createClock(),
        warnings: PreferredScareWarnings(
          alert: alert,
          leadTime: context.read<WarningLeadTimePreference>(),
          scareFilter: context.read<ScareFilterPreference>(),
        ),
      ),
    ),
    // Read by nothing: it lives for its side effects and its lifetime.
    Provider(
      lazy: false,
      create: (context) => SessionAutoEnd(
        playback: context.read<PlaybackController>(),
        selection: context.read<MovieSelection>(),
        timer: createAutoEndTimer(),
      ),
      dispose: (_, SessionAutoEnd autoEnd) => autoEnd.dispose(),
    ),
  ];
}
