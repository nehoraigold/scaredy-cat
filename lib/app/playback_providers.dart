import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/preferred_scare_warnings.dart';
import 'package:scaredy_cat/application/scare_filter_preference.dart';
import 'package:scaredy_cat/application/warning_lead_time_preference.dart';
import 'package:scaredy_cat/domain/jump_scare_alert.dart';
import 'package:scaredy_cat/domain/playback_clock.dart';

/// The [PlaybackController] and the warnings it checks. They go below the
/// [MovieSelection], [WarningLeadTimePreference] and [ScareFilterPreference]
/// providers they read.
abstract final class PlaybackProviders {
  static List<SingleChildWidget> build({
    required PlaybackClock Function() createClock,
    required JumpScareAlert alert,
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
  ];
}
