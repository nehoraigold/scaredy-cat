import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/playback/movie_end.dart';
import 'package:scaredy_cat/domain/playback/movie_timeline.dart';
import 'package:scaredy_cat/domain/playback/playback_range.dart';
import 'package:scaredy_cat/domain/playback/progress_span.dart';

import '../fakes/long_movies.dart';
import '../fakes/scare_at.dart';

void main() {
  test('AC-27: of(movie) derives what playback used to derive', () {
    final movie = movieWithScaresAt('A', [
      seconds(30),
      seconds(5),
    ], runtime: seconds(20));

    final timeline = MovieTimeline.of(movie);

    expect(timeline.schedule.inTimeOrder.map((scare) => scare.time), [
      seconds(5),
      seconds(30),
    ]);
    expect(timeline.end.time, MovieEnd(movie).time);
    expect(timeline.progressSpan.end, ProgressSpan.of(movie).end);
    expect(timeline.range.end, PlaybackRange.of(movie).end);
  });

  test('AC-27: empty alerts nothing, never ends and cannot move', () {
    final empty = MovieTimeline.empty;

    expect(empty.schedule.inTimeOrder, isEmpty);
    expect(empty.end.time, isNull);
    expect(empty.progressSpan.end, Duration.zero);
    expect(empty.range.canMoveForward(Duration.zero), isFalse);
  });

  group('#448 AC-6, AC-8: stepFrom', () {
    const forward = Duration(minutes: 5);
    final withRuntime = MovieTimeline.of(longMovie);
    final endless = MovieTimeline.of(endlessMovie);

    test('is null when the step would reach the runtime', () {
      expect(withRuntime.stepFrom(minutes(94, 59), forward), minutes(99, 59));
      for (final position in [minutes(95), minutes(99, 59), minutes(100)]) {
        expect(withRuntime.stepFrom(position, forward), isNull);
      }
      expect(withRuntime.stepFrom(minutes(99, 59), -forward), minutes(94, 59));
    });

    test('stops at the start, and is null there', () {
      expect(withRuntime.stepFrom(minutes(3), -forward), Duration.zero);
      expect(withRuntime.stepFrom(Duration.zero, -forward), isNull);
    });

    test('with no runtime stops at the last scare, and is null there', () {
      expect(endless.stepFrom(minutes(47), forward), minutes(50));
      expect(endless.stepFrom(minutes(50), forward), isNull);
      expect(endless.stepFrom(minutes(55), forward), isNull);
      expect(endless.stepFrom(minutes(55), -forward), minutes(50));
    });
  });
}
