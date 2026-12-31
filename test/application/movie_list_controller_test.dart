import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/movies/movie_list_state.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/fake_saved_movie_list_reader.dart';
import '../fakes/pending_movie_reader.dart';
import '../fakes/recording_refresh_failure_reporter.dart';
import '../fakes/sample_movies.dart';

/// A controller with nothing saved, as in a bundled build.
MovieListController _controller(MovieReader reader) => MovieListController(
  reader,
  failures: RecordingRefreshFailureReporter(),
  canRefresh: true,
  saved: FakeSavedMovieListReader(),
);

void main() {
  test('AC-1: starts loading and does not read until load()', () {
    final reader = FakeMovieReader.returning(SampleMovies.two);

    final controller = _controller(reader);

    expect(controller.state, isA<MovieListLoading>());
    expect(reader.callCount, 0);
  });

  test(
    'AC-21: a successful load exposes an unmodifiable list and notifies',
    () async {
      final controller = _controller(
        FakeMovieReader.returning(SampleMovies.two),
      );
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.load();

      final state = controller.state as MovieListLoaded;
      expect(state.movies, SampleMovies.two);
      expect(
        () => state.movies.add(SampleMovies.haunting),
        throwsUnsupportedError,
      );
      expect(notifications, greaterThan(0));
    },
  );

  test(
    'AC-22: a failed load carries the same failure and does not throw',
    () async {
      const failures = <MovieLoadFailure>[
        MovieNetworkFailure(),
        MovieServerFailure(500),
        MovieDataFailure(),
      ];
      for (final failure in failures) {
        final controller = _controller(FakeMovieReader.failing(failure));

        await controller.load();

        final state = controller.state as MovieListFailed;
        expect(state.failure, same(failure));
      }
    },
  );

  test('AC-23: calls during an in-flight load do not read again', () async {
    final reader = PendingMovieReader();
    final controller = _controller(reader);

    final firstLoad = controller.load();
    for (var call = 0; call < 3; call++) {
      unawaited(controller.load());
    }
    reader.complete(SampleMovies.two);
    await firstLoad;

    expect(reader.callCount, 1);
  });

  test('AC-24: a retry after a failure can succeed', () async {
    final reader = FakeMovieReader.failing(const MovieNetworkFailure());
    final controller = _controller(reader);
    await controller.load();

    reader.returnNext(SampleMovies.two);
    await controller.load();

    expect(controller.state, isA<MovieListLoaded>());
  });

  test('AC-25: disposing during a load does not notify afterwards', () async {
    final reader = PendingMovieReader();
    final controller = _controller(reader);
    var notifications = 0;
    controller.addListener(() => notifications++);
    final load = controller.load();

    controller.dispose();
    reader.complete(SampleMovies.two);
    await load;

    expect(notifications, 0);
  });

  test('E-3: two sequential loads read twice', () async {
    final reader = FakeMovieReader.returning(SampleMovies.two);
    final controller = _controller(reader);

    await controller.load();
    await controller.load();

    expect(reader.callCount, 2);
  });
}
