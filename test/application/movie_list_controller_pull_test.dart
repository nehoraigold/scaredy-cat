import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/movies/movie_list_state.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/pending_movie_reader.dart';
import '../fakes/sample_movies.dart';
import '../fakes/sequenced_movie_reader.dart';
import 'movie_list_backend_rig.dart';
import 'movie_list_pull_rig.dart';

void main() {
  late MovieListPullRig rig;

  setUp(() => rig = MovieListPullRig());

  test('AC-1: a pull shows the new list at once, saves it and returns '
      'true', () async {
    final backend = MovieListBackendRig();
    await backend.saveList(MovieListBackendRig.listA);
    final controller = backend.launch();
    await controller.load();
    backend.payload = MovieListBackendRig.listB;

    final updated = await controller.refresh();

    expect(updated, isTrue);
    expect(titlesOf(controller), ['Film B1', 'Film B2']);
    expect(backend.store.payload?.bytes, MovieListBackendRig.listB);
  });

  test('AC-10: a pull during an automatic download joins it and shows its '
      'result', () async {
    final reader = PendingMovieReader();
    final controller = rig.launch(reader);
    unawaited(controller.load());
    await pumpEventQueue();

    final pull = controller.refresh();
    reader.complete(SampleMovies.two);

    expect(await pull, isTrue);
    expect(reader.callCount, 1);
    expect((controller.state as MovieListLoaded).movies, SampleMovies.two);
  });

  test('AC-24: a failed pull shows the held list first, so the notice dates '
      'the list on screen', () async {
    final reader = SequencedMovieReader([
      FakeMovieReader.returning(SampleMovies.two),
      FakeMovieReader.failing(const MovieNetworkFailure()),
    ]);
    final controller = await rig.launched(reader);
    final heldAt = controller.lastGoodDownloadAt;

    rig.clock.advance(const Duration(hours: 3));
    await controller.refresh();

    expect((controller.state as MovieListLoaded).movies, SampleMovies.two);
    expect(rig.failures.reported.single.savedAt, heldAt);
  });

  for (final failure in const <MovieLoadFailure>[
    MovieNetworkFailure(),
    MovieServerFailure(500),
    MovieDataFailure(),
  ]) {
    test('AC-25: a pull failing with ${failure.runtimeType} returns false and '
        'never throws', () async {
      final reader = FakeMovieReader.returning(SampleMovies.two);
      final controller = await rig.launched(reader);
      reader.failNext(failure);

      await expectLater(controller.refresh(), completion(isFalse));
    });
  }

  test('AC-26: with canRefresh false, a pull does nothing', () async {
    final reader = FakeMovieReader.returning(SampleMovies.two);
    final controller = await rig.launched(reader, canRefresh: false);

    expect(await controller.refresh(), isFalse);
    expect(reader.callCount, 1);
  });

  test('AC-26: while loading, a pull does nothing', () async {
    final reader = PendingMovieReader();
    final controller = rig.launch(reader, savedAge: null);
    unawaited(controller.load());
    await pumpEventQueue();

    expect(await controller.refresh(), isFalse);
    expect(reader.callCount, 1);
  });

  test('AC-26: on the error screen, a pull does nothing', () async {
    final reader = FakeMovieReader.failing(const MovieNetworkFailure());
    final controller = await rig.launched(reader, savedAge: null);

    expect(await controller.refresh(), isFalse);
    expect(controller.state, isA<MovieListFailed>());
    expect(reader.callCount, 1);
  });
}
