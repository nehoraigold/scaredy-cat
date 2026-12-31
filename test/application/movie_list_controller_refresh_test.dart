import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/movies/movie_list_state.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/fake_saved_movie_list_reader.dart';
import '../fakes/fake_wall_clock.dart';
import '../fakes/pending_movie_reader.dart';
import '../fakes/recording_refresh_failure_reporter.dart';
import '../fakes/sample_movies.dart';

void main() {
  test('EC-8: load and automatic refreshes share one download and finish '
      'together', () async {
    final reader = PendingMovieReader();
    final controller = MovieListController(
      reader,
      failures: RecordingRefreshFailureReporter(),
      canRefresh: true,
      saved: FakeSavedMovieListReader(),
    );
    var finished = 0;

    for (final call in [
      controller.load,
      controller.refreshAutomatically,
      controller.refreshAutomatically,
    ]) {
      unawaited(call().then((_) => finished++));
    }
    await pumpEventQueue();
    expect(finished, 0);

    reader.complete(SampleMovies.two);
    await pumpEventQueue();
    expect(reader.callCount, 1);
    expect(finished, 3);
  });

  test('EC-8: refreshes during an automatic download join it', () async {
    final reader = PendingMovieReader();
    final controller = MovieListController(
      reader,
      failures: RecordingRefreshFailureReporter(),
      canRefresh: true,
      saved: FakeSavedMovieListReader.holding(SampleMovies.two),
    );
    unawaited(controller.load());
    await pumpEventQueue();

    unawaited(controller.refreshAutomatically());
    unawaited(controller.refreshAutomatically());
    reader.complete(const []);
    await pumpEventQueue();

    expect(reader.callCount, 1);
  });

  test(
    'EC-10: from the error screen, a refresh loads with the loading view',
    () async {
      final reader = FakeMovieReader.failing(const MovieNetworkFailure());
      final controller = MovieListController(
        reader,
        failures: RecordingRefreshFailureReporter(),
        canRefresh: true,
        saved: FakeSavedMovieListReader(),
      );
      await controller.load();
      final states = <MovieListState>[];
      controller.addListener(() => states.add(controller.state));

      reader.returnNext(SampleMovies.two);
      await controller.refreshAutomatically();

      expect(states.first, isA<MovieListLoading>());
      expect((controller.state as MovieListLoaded).movies, SampleMovies.two);
    },
  );

  test('EC-11: a failure keeps the last good time and goes to the reporter; '
      'a later success withdraws it and moves both times', () async {
    final reader = FakeMovieReader.failing(const MovieServerFailure(503));
    final clock = FakeWallClock();
    final failures = RecordingRefreshFailureReporter();
    final controller = MovieListController(
      reader,
      failures: failures,
      canRefresh: true,
      saved: FakeSavedMovieListReader.holding(SampleMovies.two),
      now: clock.call,
    );
    var notifications = 0;
    await controller.load();
    controller.addListener(() => notifications++);

    clock.advance(const Duration(hours: 2));
    await controller.refreshAutomatically();
    expect(failures.reported.last.failure, isA<MovieServerFailure>());
    expect(controller.lastDownloadAttemptAt, clock.current);
    expect(
      controller.lastGoodDownloadAt,
      FakeSavedMovieListReader.defaultSavedAt,
    );
    expect(notifications, 0);

    clock.advance(const Duration(hours: 2));
    reader.returnNext(SampleMovies.two);
    await controller.refreshAutomatically();
    expect(failures.withdrawals, 1);
    expect(controller.lastGoodDownloadAt, clock.current);
    expect(controller.lastDownloadAttemptAt, clock.current);
  });

  test('EC-13: disposing during the saved read or a download neither '
      'notifies nor throws', () async {
    final reader = PendingMovieReader();
    final controller = MovieListController(
      reader,
      failures: RecordingRefreshFailureReporter(),
      canRefresh: true,
      saved: FakeSavedMovieListReader.holding(SampleMovies.two),
    );
    var notifications = 0;
    controller.addListener(() => notifications++);
    final load = controller.load();

    controller.dispose();
    reader.fail(const MovieNetworkFailure());

    await expectLater(load, completes);
    expect(notifications, 0);
  });

  test('showLatest with nothing held changes nothing', () async {
    final controller = MovieListController(
      FakeMovieReader.returning(SampleMovies.two),
      failures: RecordingRefreshFailureReporter(),
      canRefresh: true,
      saved: FakeSavedMovieListReader(),
    );
    await controller.load();
    final shown = controller.state;

    controller.showLatest();

    expect(controller.state, same(shown));
  });
}
