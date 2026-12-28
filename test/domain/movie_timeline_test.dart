import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movie_end.dart';
import 'package:scaredy_cat/domain/movie_timeline.dart';
import 'package:scaredy_cat/domain/playback_range.dart';
import 'package:scaredy_cat/domain/progress_span.dart';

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
}
