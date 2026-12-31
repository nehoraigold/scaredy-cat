import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/playback/movie_end.dart';

import '../fakes/scare_at.dart';

const _runtime = Duration(hours: 1, minutes: 35);
const _lastScare = Duration(hours: 1);
const _second = Duration(seconds: 1);

void main() {
  test('AC-10: the end is the runtime, reached at exactly that time', () {
    final end = MovieEnd(
      movieWithScaresAt('A', [_lastScare], runtime: _runtime),
    );

    expect(end.time, _runtime);
    expect(end.hasPassed(_runtime - _second), isFalse);
    expect(end.hasPassed(_runtime), isTrue);
    expect(end.hasPassed(_runtime + _second), isTrue);
  });

  test('AC-11: a runtime before the last scare is clamped to the scare', () {
    final end = MovieEnd(
      movieWithScaresAt('A', [
        _runtime + const Duration(minutes: 5),
        _lastScare,
      ], runtime: _runtime),
    );

    expect(end.time, _runtime + const Duration(minutes: 5));
    expect(end.hasPassed(_runtime), isFalse);
  });

  test('AC-12: with no runtime the movie never ends', () {
    const tenHours = Duration(hours: 10);
    for (final end in [
      MovieEnd.unknown,
      MovieEnd(movieWithScaresAt('A', [_lastScare])),
    ]) {
      expect(end.time, isNull);
      expect(end.hasPassed(Duration.zero), isFalse);
      expect(end.hasPassed(tenHours), isFalse);
    }
  });

  test('#251 E-10: the timeline ends at the runtime, else the last scare', () {
    final withRuntime = movieWithScaresAt('A', [_lastScare], runtime: _runtime);
    final shortRuntime = movieWithScaresAt('B', [_lastScare], runtime: _second);

    expect(MovieEnd.timelineEnd(withRuntime), _runtime);
    expect(MovieEnd.timelineEnd(shortRuntime), _lastScare);
    expect(
      MovieEnd.timelineEnd(movieWithScaresAt('C', [_lastScare])),
      _lastScare,
    );
    expect(MovieEnd.timelineEnd(movieWithScaresAt('D', [])), Duration.zero);
  });

  test('#448 AC-21, AC-22: limit stops at the end, if there is one', () {
    final end = MovieEnd(
      movieWithScaresAt('A', [_lastScare], runtime: _runtime),
    );

    expect(end.limit(_runtime - _second), _runtime - _second);
    expect(end.limit(_runtime + _second), _runtime);
    expect(MovieEnd.unknown.limit(_runtime), _runtime);
  });

  test('AC-13: a movie with no scares ends at its runtime, if it has one', () {
    final withRuntime = MovieEnd(movieWithScaresAt('A', [], runtime: _runtime));
    final withoutRuntime = MovieEnd(movieWithScaresAt('B', []));

    expect(withRuntime.time, _runtime);
    expect(withRuntime.hasPassed(_runtime), isTrue);
    expect(withoutRuntime.hasPassed(const Duration(hours: 10)), isFalse);
  });
}
