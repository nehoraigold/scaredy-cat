import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/movies/movie_list_state.dart';
import 'package:scaredy_cat/domain/movies/movie_list_age.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/fake_saved_movie_list_reader.dart';
import '../fakes/fake_wall_clock.dart';
import '../fakes/movie_payloads.dart';
import '../fakes/pending_movie_reader.dart';
import '../fakes/recording_refresh_failure_reporter.dart';
import '../fakes/report_capture.dart';
import '../fakes/sample_movies.dart';
import 'movie_list_backend_rig.dart';

const _filmA = ['Film A'];
const _filmsB = ['Film B1', 'Film B2'];

void main() {
  late MovieListBackendRig rig;

  setUp(() => rig = MovieListBackendRig());

  test('AC-2: with a saved list, a failed download still shows it', () async {
    final controller = MovieListController(
      FakeMovieReader.failing(const MovieNetworkFailure()),
      failures: RecordingRefreshFailureReporter(),
      canRefresh: true,
      saved: FakeSavedMovieListReader.holding(SampleMovies.two),
    );

    await controller.load();

    expect(controller.state, isA<MovieListLoaded>());
    expect((controller.state as MovieListLoaded).movies, SampleMovies.two);
  });

  test('AC-4: an invalid download keeps the list on screen and the saved '
      'list, and records the failure', () async {
    await rig.saveList(MovieListBackendRig.listA);
    final controller = rig.launch();
    await controller.load();
    final saved = rig.store.payload;

    rig.payload = MoviePayloads.malformed['not JSON']!;
    rig.clock.advance(MovieListAge.staleAfter);
    await controller.refreshAutomatically();

    expect(titlesOf(controller), _filmA);
    expect(rig.failures.reported.single.failure, isA<MovieDataFailure>());
    expect(rig.store.payload, same(saved));
  });

  test(
    'AC-5: with nothing saved, it waits for the download, then shows it',
    () async {
      final reader = PendingMovieReader();
      final clock = FakeWallClock();
      final controller = MovieListController(
        reader,
        failures: RecordingRefreshFailureReporter(),
        canRefresh: true,
        saved: FakeSavedMovieListReader(),
        now: clock.call,
      );

      final load = controller.load();
      await pumpEventQueue();
      expect(controller.state, isA<MovieListLoading>());

      clock.advance(const Duration(seconds: 3));
      reader.complete(SampleMovies.two);
      await load;
      expect((controller.state as MovieListLoaded).movies, SampleMovies.two);
      expect(controller.lastGoodDownloadAt, clock.current);
    },
  );

  test('AC-8: a saved list shows without waiting for the download', () async {
    final reader = PendingMovieReader();
    final controller = MovieListController(
      reader,
      failures: RecordingRefreshFailureReporter(),
      canRefresh: true,
      saved: FakeSavedMovieListReader.holding(SampleMovies.two),
    );
    final states = <MovieListState>[];
    controller.addListener(() => states.add(controller.state));

    unawaited(controller.load());
    await pumpEventQueue();

    expect(reader.callCount, 1);
    expect((controller.state as MovieListLoaded).movies, SampleMovies.two);
    expect(states, everyElement(isA<MovieListLoaded>()));
    expect(
      controller.lastGoodDownloadAt,
      FakeSavedMovieListReader.defaultSavedAt,
    );
  });

  test(
    'AC-9: an automatic download is saved but never changes the screen',
    () async {
      await rig.saveList(MovieListBackendRig.listA);
      final controller = rig.launch();
      await controller.load();
      var notifications = 0;
      controller.addListener(() => notifications++);

      rig.payload = MovieListBackendRig.listB;
      await controller.refreshAutomatically();

      expect(titlesOf(controller), _filmA);
      expect(notifications, 0);
      expect(rig.store.payload?.bytes, MovieListBackendRig.listB);
    },
  );

  test('AC-10: the held list shows on reopen once, and saved at the next cold '
      'launch', () async {
    await rig.saveList(MovieListBackendRig.listA);
    final controller = rig.launch();
    rig.payload = MovieListBackendRig.listB;
    await controller.load();
    expect(titlesOf(controller), _filmA);

    controller.showLatest();
    expect(titlesOf(controller), _filmsB);
    final shown = controller.state;
    controller.showLatest();
    expect(controller.state, same(shown));

    final relaunched = rig.launch();
    unawaited(relaunched.load());
    await pumpEventQueue();
    expect(titlesOf(relaunched), _filmsB);
  });

  test(
    'AC-11: a cold launch with a saved list downloads exactly once',
    () async {
      await rig.saveList(MovieListBackendRig.listA);

      await rig.launch().load();

      expect(rig.requests, 1);
    },
  );

  test('EC-4: a failed save still counts as a good download', () async {
    final reported = captureReports();
    rig.store.failWrites = true;
    final controller = rig.launch();

    await controller.load();

    expect(titlesOf(controller), _filmA);
    expect(controller.lastGoodDownloadAt, rig.clock.current);
    expect(reported, hasLength(1));
  });

  test('EC-12: a saved empty list shows as an empty list', () async {
    await rig.saveList(MoviePayloads.emptyList);
    rig.status = 503;
    final controller = rig.launch();

    await controller.load();

    expect(titlesOf(controller), isEmpty);
  });
}
