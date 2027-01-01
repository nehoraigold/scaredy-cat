import 'package:scaredy_cat/composition_root/scaredy_cat_app.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';

import 'fake_ports.dart';
import 'in_memory_preference_store.dart';
import 'recording_missed_warning_reporter.dart';
import 'test_movie_list_sources.dart';

/// The app over [reader] and new fakes. It passes none of the optional
/// parameters, so tests can check the app's own defaults.
ScaredyCatApp buildApp(MovieReader reader) => ScaredyCatApp(
  movieListSources: TestMovieListSources.bundled(reader),
  playbackTimers: FakePorts.playbackTimers(),
  haptics: FakePorts.haptics(),
  device: FakePorts.device(),
  backgroundWarnings: FakePorts.backgroundWarnings(),
  missedWarnings: RecordingMissedWarningReporter(),
  preferenceStore: InMemoryPreferenceStore(),
);
