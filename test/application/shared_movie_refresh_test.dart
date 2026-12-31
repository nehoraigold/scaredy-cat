import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/movies/movie_list_download.dart';
import 'package:scaredy_cat/application/movies/shared_movie_refresh.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/domain/movies/movie_reader.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/pending_movie_reader.dart';
import '../fakes/sample_movies.dart';

const _failure = MovieServerFailure(503);

/// Records what a [SharedMovieRefresh] over [reader] reports, and answers
/// each good download with [answer].
class _Rig {
  _Rig(MovieReader reader, {this.answer = true}) {
    refreshes = SharedMovieRefresh(
      MovieListDownload(reader),
      onDownloaded: (movies, {required isPulled}) {
        downloaded.add((movies: movies, isPulled: isPulled));
        return answer;
      },
      onFailed: (failure, {required isPulled}) =>
          failed.add((failure: failure, isPulled: isPulled)),
    );
  }

  final bool answer;
  late final SharedMovieRefresh refreshes;
  final downloaded = <({List<Movie> movies, bool isPulled})>[];
  final failed = <({MovieLoadFailure failure, bool isPulled})>[];
}

void main() {
  for (final answer in [true, false]) {
    test('AC-1: a pull that joins an automatic download shares its one '
        'outcome, $answer', () async {
      final reader = PendingMovieReader();
      final rig = _Rig(reader, answer: answer);

      final automatic = rig.refreshes.join(isPull: false);
      await pumpEventQueue();
      final pull = rig.refreshes.join(isPull: true);
      reader.complete(SampleMovies.two);

      expect(await Future.wait([automatic, pull]), [answer, answer]);
      expect(reader.callCount, 1);
      expect(rig.downloaded.single.movies, SampleMovies.two);
      expect(rig.downloaded.single.isPulled, isTrue);
      expect(rig.failed, isEmpty);
    });
  }

  group('AC-2: a download counts as pulled', () {
    for (final (label, joins, isPulled) in [
      ('never when no pull joined', [false, false], false),
      ('when an automatic refresh joined the pull', [true, false], true),
    ]) {
      test(label, () async {
        final rig = _Rig(FakeMovieReader.returning(SampleMovies.two));

        await Future.wait([
          for (final isPull in joins) rig.refreshes.join(isPull: isPull),
        ]);

        expect(rig.downloaded.single.isPulled, isPulled);
      });
    }
  });

  test('AC-3: a shared download that fails is reported once and completes '
      'every join with false', () async {
    final reader = PendingMovieReader();
    final rig = _Rig(reader);

    final joins = [
      rig.refreshes.join(isPull: false),
      rig.refreshes.join(isPull: true),
    ];
    reader.fail(_failure);

    expect(await Future.wait(joins), [false, false]);
    expect(rig.failed.single.failure, same(_failure));
    expect(rig.failed.single.isPulled, isTrue);
    expect(rig.downloaded, isEmpty);
  });

  group('AC-4: an automatic refresh starts afresh', () {
    test('after a pull that succeeded', () async {
      final reader = FakeMovieReader.returning(SampleMovies.two);
      final rig = _Rig(reader);
      await rig.refreshes.join(isPull: true);

      await rig.refreshes.join(isPull: false);

      expect(reader.callCount, 2);
      expect(rig.downloaded.map((call) => call.isPulled), [true, false]);
    });

    test('after a pull that failed', () async {
      final reader = FakeMovieReader.failing(_failure);
      final rig = _Rig(reader);
      await rig.refreshes.join(isPull: true);

      await rig.refreshes.join(isPull: false);

      expect(reader.callCount, 2);
      expect(rig.failed.map((call) => call.isPulled), [true, false]);
    });
  });
}
