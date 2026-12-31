import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/playback/progress_span.dart';
import 'package:scaredy_cat/domain/playback/scare_mark.dart';

import '../fakes/scare_at.dart';

const _major = JumpScareType.major;
const _minor = JumpScareType.minor;
const _unknown = JumpScareType.unknown;

List<ScareMark> _marksOf(Movie movie) =>
    ProgressSpan.of(movie).marksOf(JumpScareSchedule(movie.jumpScares));

List<double> _positionsOf(List<int> scares, {Duration? runtime}) => [
  for (final mark in _marksOf(
    movieWithScaresAt('A', scares.map(seconds).toList(), runtime: runtime),
  ))
    mark.position,
];

void main() {
  test('#405 AC-1: every scare is marked in time order, with its type', () {
    final marks = _marksOf(
      movieWithTypedScares({
        75: _unknown,
        25: _major,
        50: _minor,
      }, runtime: seconds(100)),
    );

    expect(marks, const [
      ScareMark(position: 0.25, type: _major),
      ScareMark(position: 0.5, type: _minor),
      ScareMark(position: 0.75, type: _unknown),
    ]);
  });

  for (final (name, scares, runtime, positions) in [
    ('no scares', <int>[], seconds(100), <double>[]),
    ('a scare at 0:00', [0], seconds(100), [0.0]),
    ('no runtime', [20, 80], null, [0.25, 1.0]),
    ('scares after the runtime', [40, 80, 100], seconds(60), [0.4, 0.8, 1.0]),
    ('only a scare at 0:00 and no runtime', [0], null, [1.0]),
    ('two scares at once', [50, 50], seconds(100), [0.5, 0.5]),
  ]) {
    test('#405 AC-2: $name marks $positions', () {
      expect(_positionsOf(scares, runtime: runtime), positions);
    });
  }

  test('#405 AC-1: marks are equal by position and type', () {
    const mark = ScareMark(position: 0.5, type: _major);
    final computed = _marksOf(
      movieWithTypedScares({50: _major}, runtime: seconds(100)),
    ).single;

    expect(computed, mark);
    expect(computed.hashCode, mark.hashCode);
    expect(mark, isNot(const ScareMark(position: 0.5, type: _minor)));
    expect(mark, isNot(const ScareMark(position: 0.6, type: _major)));
  });
}
