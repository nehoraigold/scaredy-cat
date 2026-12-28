import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movie_end.dart';
import 'package:scaredy_cat/domain/movie_timeline.dart';
import 'package:scaredy_cat/domain/playback_range.dart';
import 'package:scaredy_cat/domain/progress_span.dart';

import '../fakes/scare_at.dart';

void _expectMatchesParts(Movie movie) {
  final timeline = MovieTimeline.of(movie);
  final scheduleTimes = timeline.schedule.inTimeOrder.map((s) => s.time);

  expect(
    scheduleTimes,
    JumpScareSchedule(movie.jumpScares).inTimeOrder.map((s) => s.time),
  );
  expect(timeline.end.time, MovieEnd(movie).time);
  expect(timeline.progressSpan.end, ProgressSpan.of(movie).end);
  expect(timeline.range.end, PlaybackRange.of(movie).end);
}

void main() {
  test('AC-27: of(movie) matches the parts built one by one', () {
    _expectMatchesParts(
      movieWithScaresAt('A', [seconds(40), seconds(10)], runtime: seconds(90)),
    );
  });

  test('AC-27: a last scare after the runtime moves every end to it', () {
    final timeline = MovieTimeline.of(
      movieWithScaresAt('A', [seconds(10), seconds(40)], runtime: seconds(20)),
    );

    expect(timeline.end.time, seconds(40));
    expect(timeline.progressSpan.end, seconds(40));
    expect(timeline.range.end, seconds(40));
  });

  test('AC-27: with no runtime the end is unknown but the range runs', () {
    final movie = movieWithScaresAt('A', [seconds(10), seconds(40)]);
    _expectMatchesParts(movie);

    final timeline = MovieTimeline.of(movie);
    expect(timeline.end.time, isNull);
    expect(timeline.range.end, seconds(40));
  });

  test('empty has no scares, no end and nothing to move through', () {
    final timeline = MovieTimeline.empty;

    expect(timeline.schedule.inTimeOrder, isEmpty);
    expect(timeline.end.time, isNull);
    expect(timeline.progressSpan.end, Duration.zero);
    expect(timeline.range.end, Duration.zero);
  });
}
