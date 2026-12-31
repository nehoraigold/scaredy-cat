import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/session_restorer.dart';

import 'fake_saved_session_store.dart';
import 'fake_wall_clock.dart';
import 'recording_background_warning_scheduler.dart';
import 'recording_restorable_playback.dart';

/// A [SessionRestorer] with nothing saved, for a test that builds the Movies
/// tab without the rest of the app.
SessionRestorer nothingToRestore() => SessionRestorer(
  store: FakeSavedSessionStore(),
  movies: Future.value([]),
  warningsLoaded: Future.value(),
  scheduler: RecordingBackgroundWarningScheduler(),
  playback: RecordingRestorablePlayback(),
  selection: MovieSelection(),
  now: FakeWallClock().call,
);
