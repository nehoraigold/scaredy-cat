import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/movies/movie_list_controller.dart';
import 'package:scaredy_cat/application/movies/movie_list_state.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/movie_builder.dart';
import '../fakes/pending_movie_reader.dart';
import '../fakes/sample_movies.dart';
import '../fakes/sequenced_movie_reader.dart';
import 'movie_list_pull_rig.dart';

const _failure = MovieNetworkFailure();
final _newer = [buildMovie(title: 'Newer')];
final _newest = [buildMovie(title: 'Newest')];

List<Movie> _moviesOf(MovieListController controller) =>
    (controller.state as MovieListLoaded).movies;

void main() {
  late MovieListPullRig rig;
  late PendingMovieReader pending;

  setUp(() {
    rig = MovieListPullRig();
    pending = PendingMovieReader();
  });

  group('AC-9: a failed download on a fresh list gives one notice', () {
    test('when a pull joins an automatic download', () async {
      final controller = rig.launch(pending);
      unawaited(controller.load());
      await pumpEventQueue();

      final pull = controller.refresh();
      pending.fail(_failure);

      expect(await pull, isFalse);
      expect(pending.callCount, 1);
      expect(rig.failures.reported, hasLength(1));
    });

    test('when an automatic refresh joins a pull', () async {
      final controller = await rig.launched(
        SequencedMovieReader([FakeMovieReader.failing(_failure), pending]),
      );

      final pull = controller.refresh();
      final automatic = controller.refreshAutomatically();
      pending.fail(_failure);
      await automatic;

      expect(await pull, isFalse);
      expect(pending.callCount, 1);
      expect(rig.failures.reported, hasLength(1));
    });
  });

  group('AC-10: a shared download shows once, and the next automatic one is '
      'held', () {
    for (final (label, join) in [
      (
        'two pulls',
        (MovieListController controller) => [
          controller.refresh(),
          controller.refresh(),
        ],
      ),
      (
        'a pull and an automatic refresh',
        (MovieListController controller) {
          final pull = controller.refresh();
          unawaited(controller.refreshAutomatically());
          return [pull];
        },
      ),
    ]) {
      test(label, () async {
        final controller = await rig.launched(
          SequencedMovieReader([
            FakeMovieReader.returning(SampleMovies.two),
            pending,
            FakeMovieReader.returning(_newest),
          ]),
        );
        var notifications = 0;
        controller.addListener(() => notifications++);

        final pulls = join(controller);
        pending.complete(_newer);

        expect(await Future.wait(pulls), everyElement(isTrue));
        await pumpEventQueue();
        expect(pending.callCount, 1);
        expect(_moviesOf(controller), _newer);
        expect(notifications, 1);

        await controller.refreshAutomatically();
        expect(_moviesOf(controller), _newer);
        expect(notifications, 1);

        controller.showLatest();
        expect(_moviesOf(controller), _newest);
        expect(notifications, 2);
      });
    }
  });

  test('AC-11: a pull that downloads an empty list shows it', () async {
    final reader = FakeMovieReader.returning(SampleMovies.two);
    final controller = await rig.launched(reader);
    reader.returnNext(const []);

    expect(await controller.refresh(), isTrue);
    expect(_moviesOf(controller), isEmpty);
  });

  group('AC-12: disposing during a pull completes it with false and changes '
      'nothing', () {
    for (final (label, finish) in [
      (
        'when it then succeeds',
        (PendingMovieReader reader) => reader.complete(_newer),
      ),
      (
        'when it then fails',
        (PendingMovieReader reader) => reader.fail(_failure),
      ),
    ]) {
      test(label, () async {
        final controller = await rig.launched(
          SequencedMovieReader([
            FakeMovieReader.returning(SampleMovies.two),
            pending,
          ]),
        );
        final withdrawals = rig.failures.withdrawals;
        var notifications = 0;
        controller.addListener(() => notifications++);

        final pull = controller.refresh();
        await pumpEventQueue();
        controller.dispose();
        finish(pending);

        expect(await pull, isFalse);
        expect(notifications, 0);
        expect(rig.failures.reported, isEmpty);
        expect(rig.failures.withdrawals, withdrawals);
      });
    }
  });
}
