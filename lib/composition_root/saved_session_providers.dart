import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/latest_session_save.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/application/playback/session_keeper.dart';
import 'package:scaredy_cat/application/playback/session_restorer.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/composition_root/first_movie_list.dart';
import 'package:scaredy_cat/data/playback/preference_saved_session_store.dart';
import 'package:scaredy_cat/domain/playback/saved_session_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_scheduler.dart';

/// The [SessionKeeper] that saves the running session and the
/// [SessionRestorer] that continues it at the next launch. They go last,
/// because they read playback, the settings and the movie list.
abstract final class SavedSessionProviders {
  static List<SingleChildWidget> build({
    required PreferenceStore preferenceStore,
    required BackgroundWarningScheduler scheduler,
    required DateTime Function() now,
  }) {
    final store = PreferenceSavedSessionStore(preferenceStore);
    return [
      // Read by nothing: it lives for its side effects and its lifetime.
      Provider(
        lazy: false,
        create: (context) => SessionKeeper(
          playback: context.read<PlaybackController>(),
          save: LatestSessionSave(store),
          now: now,
        ),
        dispose: (_, SessionKeeper keeper) => keeper.dispose(),
      ),
      ChangeNotifierProvider(
        lazy: false,
        create: (context) =>
            _restorer(context, store: store, scheduler: scheduler, now: now),
      ),
    ];
  }

  static SessionRestorer _restorer(
    BuildContext context, {
    required SavedSessionStore store,
    required BackgroundWarningScheduler scheduler,
    required DateTime Function() now,
  }) => SessionRestorer(
    store: store,
    movies: firstMovieList(context.read<MovieListController>()),
    warningsLoaded: Future.wait([
      context.read<WarningLeadTimePreference>().load(),
      context.read<ScareFilterPreference>().load(),
    ]),
    scheduler: scheduler,
    playback: context.read<PlaybackController>(),
    selection: context.read<MovieSelection>(),
    now: now,
  );
}
