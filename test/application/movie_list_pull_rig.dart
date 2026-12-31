import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/movies/refresh_failure_reporter.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';

import '../fakes/fake_saved_movie_list_reader.dart';
import '../fakes/fake_wall_clock.dart';
import '../fakes/recording_refresh_failure_reporter.dart';
import '../fakes/sample_movies.dart';

/// A backend build's movie list whose saved list is a given age, with a
/// fake clock and a recording failure reporter.
class MovieListPullRig {
  final clock = FakeWallClock();
  final failures = RecordingRefreshFailureReporter();

  /// Launches over [reader] with The Haunting saved [savedAge] ago, or with
  /// nothing saved when [savedAge] is null.
  MovieListController launch(
    MovieReader reader, {
    Duration? savedAge = const Duration(minutes: 1),
    bool canRefresh = true,
    RefreshFailureReporter? reporter,
  }) => MovieListController(
    reader,
    saved: savedAge == null
        ? FakeSavedMovieListReader()
        : FakeSavedMovieListReader.holding([
            SampleMovies.haunting,
          ], savedAt: clock.current.subtract(savedAge)),
    failures: reporter ?? failures,
    canRefresh: canRefresh,
    now: clock.call,
  );

  /// Launches and waits for the launch download, then forgets anything it
  /// reported, so a test sees only what comes after.
  Future<MovieListController> launched(
    MovieReader reader, {
    Duration? savedAge = const Duration(minutes: 1),
    bool canRefresh = true,
  }) async {
    final controller = launch(
      reader,
      savedAge: savedAge,
      canRefresh: canRefresh,
    );
    await controller.load();
    failures.reported.clear();
    return controller;
  }
}
