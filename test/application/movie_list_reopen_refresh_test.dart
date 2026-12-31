import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/movies/movie_list_reopen_refresh.dart';
import 'package:scaredy_cat/application/movies/movie_list_state.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

import '../fakes/fake_app_visibility.dart';
import '../fakes/fake_movie_reader.dart';
import '../fakes/fake_saved_movie_list_reader.dart';
import '../fakes/fake_wall_clock.dart';
import '../fakes/recording_refresh_failure_reporter.dart';
import '../fakes/sample_movies.dart';

/// A launched backend build: saved list shown, launch download done.
class _Reopen {
  _Reopen._(this.reader, this.clock, this.controller, this.visibility)
    : refresh = MovieListReopenRefresh(
        movies: controller,
        visibility: visibility,
        now: clock.call,
      );

  static Future<_Reopen> launched() async {
    final reader = FakeMovieReader.returning(SampleMovies.two);
    final clock = FakeWallClock();
    final controller = MovieListController(
      reader,
      failures: RecordingRefreshFailureReporter(),
      canRefresh: true,
      saved: FakeSavedMovieListReader.holding([SampleMovies.haunting]),
      now: clock.call,
    );
    await controller.load();
    return _Reopen._(reader, clock, controller, FakeAppVisibility());
  }

  final FakeMovieReader reader;
  final FakeWallClock clock;
  final MovieListController controller;
  final FakeAppVisibility visibility;
  final MovieListReopenRefresh refresh;

  /// Downloads since the launch one.
  int get downloads => reader.callCount - 1;

  List<Movie> get shown => (controller.state as MovieListLoaded).movies;

  Future<void> reopenAfter(Duration away) async {
    visibility.hide();
    clock.advance(away);
    visibility.show();
    await pumpEventQueue();
  }
}

const _interval = MovieListReopenRefresh.interval;

void main() {
  test('AC-12: a reopen after more than an hour shows the held list, then '
      'downloads once', () async {
    final app = await _Reopen.launched();

    await app.reopenAfter(const Duration(hours: 1, minutes: 1));

    expect(app.downloads, 1);
    expect(app.controller.lastDownloadAttemptAt, app.clock.current);
  });

  test('AC-12: the reopen shows the list held from launch, not the one the '
      'new download holds', () async {
    final app = await _Reopen.launched();
    expect(app.shown, [SampleMovies.haunting]);
    app.reader.returnNext([SampleMovies.quietFilm]);

    await app.reopenAfter(const Duration(hours: 2));

    expect(app.shown, SampleMovies.two);
  });

  test('AC-13: a reopen within an hour shows the held list but does not '
      'download', () async {
    final app = await _Reopen.launched();

    await app.reopenAfter(const Duration(minutes: 59));

    expect(app.shown, SampleMovies.two);
    expect(app.downloads, 0);
  });

  test(
    'AC-44, AC-13: exactly an hour does not download; a second more does',
    () async {
      final exactly = await _Reopen.launched();
      await exactly.reopenAfter(_interval);
      expect(exactly.downloads, 0);

      final justOver = await _Reopen.launched();
      await justOver.reopenAfter(_interval + const Duration(seconds: 1));
      expect(justOver.downloads, 1);
    },
  );

  test('EC-9: five quick reopens after two hours download once', () async {
    final app = await _Reopen.launched();
    app.clock.advance(const Duration(hours: 2));

    for (var reopen = 0; reopen < 5; reopen++) {
      await app.reopenAfter(Duration.zero);
    }

    expect(app.downloads, 1);
  });

  test('hiding the app never downloads', () async {
    final app = await _Reopen.launched();
    app.clock.advance(const Duration(hours: 2));

    app.visibility.hide();
    await pumpEventQueue();

    expect(app.downloads, 0);
  });

  test('EC-13: dispose disposes the visibility, and later reopens never '
      'download', () async {
    final app = await _Reopen.launched();

    app.refresh.dispose();
    await app.reopenAfter(const Duration(hours: 2));

    expect(app.visibility.isDisposed, isTrue);
    expect(app.downloads, 0);
  });

  test('EC-15: a clock moved back neither downloads nor throws', () async {
    final app = await _Reopen.launched();

    await app.reopenAfter(const Duration(hours: -3));

    expect(app.downloads, 0);
  });
}
