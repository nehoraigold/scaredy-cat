import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/movies/movie_list_reopen_refresh.dart';
import 'package:scaredy_cat/application/movies/movie_list_state.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/fake_app_visibility.dart';
import '../fakes/fake_movie_reader.dart';
import '../fakes/fake_saved_movie_list_reader.dart';
import '../fakes/fake_wall_clock.dart';
import '../fakes/recording_refresh_failure_reporter.dart';
import '../fakes/sample_movies.dart';

/// A backend build with a saved list, whose launch load is up to the test.
class _Reopen {
  _Reopen() {
    MovieListReopenRefresh(
      movies: controller,
      visibility: _visibility,
      now: _clock.call,
    );
  }

  final reader = FakeMovieReader.returning(SampleMovies.two);
  final _clock = FakeWallClock();
  final _visibility = FakeAppVisibility();
  late final controller = MovieListController(
    reader,
    failures: RecordingRefreshFailureReporter(),
    canRefresh: true,
    saved: FakeSavedMovieListReader.holding([SampleMovies.haunting]),
    now: _clock.call,
  );

  List<Movie> get shown => (controller.state as MovieListLoaded).movies;

  Future<void> reopenAfter(Duration away) async {
    _visibility.hide();
    _clock.advance(away);
    _visibility.show();
    await pumpEventQueue();
  }
}

void main() {
  test('AC-4: a reopen before any download attempt shows the saved list and '
      'downloads once', () async {
    final app = _Reopen();

    await app.reopenAfter(Duration.zero);

    expect(app.reader.callCount, 1);
    expect(app.shown, [SampleMovies.haunting]);
  });

  test('AC-5: a failed download counts as an attempt, so a reopen within an '
      'hour of it does not download', () async {
    final app = _Reopen();
    await app.controller.load();
    app.reader.failNext(const MovieNetworkFailure());

    await app.reopenAfter(const Duration(hours: 2));
    expect(app.reader.callCount, 2);

    await app.reopenAfter(const Duration(minutes: 30));
    expect(app.reader.callCount, 2);
    expect(app.shown, SampleMovies.two);
  });
}
