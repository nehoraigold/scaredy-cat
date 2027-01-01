import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../fakes/movie_builder.dart';
import '../screens/movie_timer_harness.dart';
import '../screens/next_scare_harness.dart';
import '../screens/timer_fade_harness.dart';
import 'golden_scare_description.dart';
import 'golden_test_case.dart';
import 'mockup_phone.dart';

const _major = JumpScareType.major;
const _minor = JumpScareType.minor;

/// Long enough that each minute is 1% of the ring.
const _runtime = Duration(minutes: 100);

/// A movie with a scare of the given type at each minute in [scares].
Movie _movie(Map<int, JumpScareType> scares, {Duration? runtime}) => buildMovie(
  title: 'The Haunting',
  runtime: runtime,
  jumpScares: [
    for (final MapEntry(key: minute, value: type) in scares.entries)
      JumpScare(
        time: Duration(minutes: minute),
        description: goldenScareDescription,
        type: type,
      ),
  ],
);

/// Both types, with a minor pair and a mixed pair a minute apart.
final _mixed = _movie(const {
  8: _major,
  15: _minor,
  24: _major,
  33: _minor,
  48: _minor,
  49: _minor,
  62: _major,
  63: _minor,
  78: _minor,
  88: _major,
}, runtime: _runtime);

/// Ends at its last scare, whose mark is at 12 o'clock.
final _noRuntime = _movie(const {
  10: _major,
  25: _minor,
  41: _minor,
  60: _major,
});

/// Major marks beside the type's top corners, with a major scare next.
final _besideType = _movie(const {
  8: _major,
  40: _major,
  92: _major,
}, runtime: _runtime);

/// Plays [movie] to 42 s before its scare at [minute].
Future<void> _playToBefore(
  WidgetTester tester,
  Movie movie,
  int minute, {
  bool majorOnly = false,
}) =>
    startTimerAt(tester, minute * 60 - 42, movie: movie, majorOnly: majorOnly);

/// So short that the ring is at its smallest, with both bars at 2x text.
const _shortestPhone = Size(360, 560);

Future<void> _playOnSmallestRing(WidgetTester tester) async {
  await _playToBefore(tester, _besideType, 40);
  fakeSystemBars(tester);
  useSurface(tester, _shortestPhone);
  await tester.pumpAndSettle();
  expect(
    tester.getSize(find.byType(TimerRing)).width,
    AppTimerLayout.timerRingMin,
  );
}

// Spoiler-free on is `movie_screen_playing_spoiler_free.png`.
void main() {
  testGolden(
    '#405 AC-29: playing, major and minor marks, some close together',
    goldenFile: 'goldens/ring_marks_playing.png',
    surface: mockupPhone,
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _playToBefore(tester, _mixed, 33),
  );

  testGolden(
    '#405 AC-29: under Major only just the major marks show',
    goldenFile: 'goldens/ring_marks_major_only.png',
    surface: mockupPhone,
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _playToBefore(tester, _mixed, 62, majorOnly: true),
  );

  testGolden(
    '#405 AC-29: finished, every mark still shows',
    goldenFile: 'goldens/ring_marks_finished.png',
    surface: mockupPhone,
    subject: find.byType(MovieScreen),
    pumpState: (tester) =>
        startTimerAt(tester, _runtime.inSeconds, movie: _mixed),
  );

  testGolden(
    "#405 AC-29: with no runtime the last scare's mark is at 12 o'clock",
    goldenFile: 'goldens/ring_marks_no_runtime.png',
    surface: mockupPhone,
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _playToBefore(tester, _noRuntime, 25),
  );

  testGolden(
    '#405 AC-29: on the smallest ring no mark touches the type',
    goldenFile: 'goldens/ring_marks_smallest.png',
    surface: _shortestPhone,
    subject: find.byType(MovieScreen),
    pumpState: _playOnSmallestRing,
  );
}
