import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/playback/playback_drag_controller.dart';
import 'package:scaredy_cat/application/playback/session_auto_end.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/application/warnings/preferred_scare_warnings.dart';
import 'package:scaredy_cat/domain/device/app_use.dart';
import 'package:scaredy_cat/domain/haptics/jump_scare_alert.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';
import 'package:scaredy_cat/domain/playback/one_shot_timer.dart';
import 'package:scaredy_cat/domain/playback/playback_clock.dart';

/// The [PlaybackController], the warnings it checks, and the
/// [PlaybackDragController] and [SessionAutoEnd] that follow it. They go below
/// the [MovieSelection], [WarningLeadTimePreference] and
/// [ScareFilterPreference] providers they read, and above the background
/// warnings.
abstract final class PlaybackProviders {
  static List<SingleChildWidget> build({
    required PlaybackClock Function() createClock,
    required JumpScareAlert alert,
    required TapFeedback tapFeedback,
    required AppUse Function() createAppUse,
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
    // Not lazy, so its AppUse hears about leaving the app before the one that
    // plans background warnings: a hold is cancelled first.
    ChangeNotifierProvider(
      lazy: false,
      create: (context) => PlaybackDragController(
        playback: context.read<PlaybackController>(),
        feedback: tapFeedback,
        appUse: createAppUse(),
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
