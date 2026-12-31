import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/playback_drag_controller.dart';
import 'package:scaredy_cat/application/preferred_scare_warnings.dart';
import 'package:scaredy_cat/application/scare_filter_preference.dart';
import 'package:scaredy_cat/application/session_auto_end.dart';
import 'package:scaredy_cat/application/warning_lead_time_preference.dart';
import 'package:scaredy_cat/domain/app_use.dart';
import 'package:scaredy_cat/domain/jump_scare_alert.dart';
import 'package:scaredy_cat/domain/one_shot_timer.dart';
import 'package:scaredy_cat/domain/playback_clock.dart';
import 'package:scaredy_cat/domain/tap_feedback.dart';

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
