import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/movies/movie_refresh_notices.dart';
import 'package:scaredy_cat/domain/movies/movie_list_age.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/pending_movie_reader.dart';
import '../fakes/sample_movies.dart';
import '../fakes/sequenced_movie_reader.dart';
import 'movie_list_pull_rig.dart';

const _failure = MovieNetworkFailure();
const _day = MovieListAge.staleAfter;

void main() {
  late MovieListPullRig rig;

  setUp(() => rig = MovieListPullRig());

  for (final age in const [
    Duration(minutes: 1),
    Duration(hours: 23, minutes: 59),
    Duration(days: 30),
  ]) {
    test(
      'AC-15: a failed pull reports one notice with a list $age old',
      () async {
        final controller = await rig.launched(
          FakeMovieReader.failing(_failure),
          savedAge: age,
        );

        await controller.refresh();

        expect(rig.failures.reported, hasLength(1));
      },
    );
  }

  test('AC-16: a failed automatic download with a list just under a day old '
      'reports nothing', () async {
    final controller = rig.launch(
      FakeMovieReader.failing(_failure),
      savedAge: _day - const Duration(seconds: 1),
    );

    await controller.load();

    expect(rig.failures.reported, isEmpty);
  });

  for (final age in const [_day, Duration(days: 10)]) {
    test('AC-18: a failed automatic download with a list $age old reports '
        'one notice', () async {
      final controller = rig.launch(
        FakeMovieReader.failing(_failure),
        savedAge: age,
      );

      await controller.load();

      final notice = rig.failures.reported.single;
      expect(notice.savedAt, rig.clock.current.subtract(age));
      expect(notice.failure, same(_failure));
      expect(notice.reportedAt, rig.clock.current);
    });
  }

  test('AC-19: a failed download with nothing saved reports nothing', () async {
    await rig.launch(FakeMovieReader.failing(_failure), savedAge: null).load();

    expect(rig.failures.reported, isEmpty);
  });

  test('AC-20: a pull joining a failing automatic download on a stale list '
      'gives one notice', () async {
    final reader = PendingMovieReader();
    final controller = rig.launch(reader, savedAge: const Duration(days: 2));
    unawaited(controller.load());
    await pumpEventQueue();

    final pulls = [controller.refresh(), controller.refresh()];
    reader.fail(_failure);
    await Future.wait(pulls);

    expect(rig.failures.reported, hasLength(1));
  });

  test('AC-20: an automatic refresh joining a failing pull gives one '
      'notice', () async {
    final pending = PendingMovieReader();
    final controller = await rig.launched(
      SequencedMovieReader([FakeMovieReader.failing(_failure), pending]),
      savedAge: const Duration(days: 2),
    );

    final pull = controller.refresh();
    final automatic = controller.refreshAutomatically();
    pending.fail(_failure);
    await Future.wait([pull, automatic]);

    expect(pending.callCount, 1);
    expect(rig.failures.reported, hasLength(1));
  });

  test('AC-21: two pulls that fail one after the other give two '
      'notices', () async {
    final controller = await rig.launched(FakeMovieReader.failing(_failure));

    await controller.refresh();
    await controller.refresh();

    expect(rig.failures.reported, hasLength(2));
    expect(rig.failures.reported.first, isNot(same(rig.failures.reported[1])));
  });

  test(
    'AC-22: a good download withdraws a notice that has not shown',
    () async {
      final notices = MovieRefreshNotices();
      final reader = FakeMovieReader.failing(_failure);
      final controller = rig.launch(reader, reporter: notices);
      await controller.load();
      await controller.refresh();
      expect(notices.pending, isNotNull);

      reader.returnNext(SampleMovies.two);
      await controller.refresh();

      expect(notices.pending, isNull);
      expect(notices.take(), isNull);
    },
  );
}
