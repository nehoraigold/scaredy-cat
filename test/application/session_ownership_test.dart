import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/application/playback/session_ownership.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

import '../fakes/scare_at.dart';

final _a = movieWithScaresAt('Movie A', [seconds(5)]);
final _b = movieWithScaresAt('Movie B', [seconds(8)]);

SessionOwnership _of(Movie movie, Movie? selected, PlaybackStatus status) =>
    SessionOwnership.of(movie, selected: selected, status: status);

void main() {
  group('AC-1: the selected movie owns a started session', () {
    for (final status in [
      PlaybackStatus.playing,
      PlaybackStatus.paused,
      PlaybackStatus.finished,
    ]) {
      test('AC-1: A is own while ${status.name}', () {
        expect(_of(_a, _a, status), SessionOwnership.own);
      });
    }

    test('AC-1: B is taken while A plays or is paused', () {
      expect(_of(_b, _a, PlaybackStatus.playing), SessionOwnership.taken);
      expect(_of(_b, _a, PlaybackStatus.paused), SessionOwnership.taken);
    });

    test('AC-1: B is free once A has finished', () {
      expect(_of(_b, _a, PlaybackStatus.finished), SessionOwnership.free);
    });
  });

  group('AC-2: no started session leaves every movie free', () {
    test('AC-2: nothing selected', () {
      for (final movie in [_a, _b]) {
        expect(
          _of(movie, null, PlaybackStatus.notStarted),
          SessionOwnership.free,
        );
      }
    });

    test('AC-2: A selected but never started', () {
      for (final movie in [_a, _b]) {
        expect(
          _of(movie, _a, PlaybackStatus.notStarted),
          SessionOwnership.free,
        );
      }
    });
  });

  test('EC-8: accepted: a reloaded copy of the playing movie reads taken, '
      'because ownership compares by identity', () {
    final reloadedA = movieWithScaresAt('Movie A', [seconds(5)]);

    expect(_of(reloadedA, _a, PlaybackStatus.playing), SessionOwnership.taken);
  });
}
