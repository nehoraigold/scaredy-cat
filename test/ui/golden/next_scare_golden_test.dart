import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../screens/movie_page_harness.dart';
import '../watch_movie.dart';
import 'golden_scare_description.dart';
import 'golden_test_case.dart';
import 'mockup_phone.dart';

/// One scare at 1:05, 42 s after 0:23 and 7 s after 0:58.
Movie _movieWith(String description, JumpScareType type) => buildMovie(
  title: 'The Haunting',
  runtime: seconds(90),
  jumpScares: [
    JumpScare(time: seconds(65), description: description, type: type),
  ],
);

final _minor = _movieWith(goldenScareDescription, JumpScareType.minor);
final _major = _movieWith(longestBundledDescription, JumpScareType.major);

Future<void> _playTo(
  WidgetTester tester,
  Movie movie,
  int second, {
  bool spoilerFree = false,
  double textScale = 1,
}) async {
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final app = await openMoviePage(tester, movie, spoilerFree: spoilerFree);
  await watchMovie(tester);
  app.clock.tickAt(seconds(second));
  await tester.pumpAndSettle();
}

// Spoiler-free off with a minor scare is `movie_screen_playing.png`, and at
// 2x text on a small phone `movie_screen_playing_2x_text.png`.
void main() {
  testGolden(
    '#108 AC-32: off, imminent, a major scare with the longest description',
    goldenFile: 'goldens/movie_screen_imminent_major.png',
    surface: mockupPhone,
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _playTo(tester, _major, 58),
  );

  testGolden(
    '#108 AC-32: off at 2x text, a major scare with the longest description',
    goldenFile: 'goldens/movie_screen_major_2x_text.png',
    surface: mockupPhone,
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _playTo(tester, _major, 23, textScale: 2),
  );

  testGolden(
    '#108 AC-32: spoiler-free on, playing: the type with no description',
    goldenFile: 'goldens/movie_screen_playing_spoiler_free.png',
    surface: mockupPhone,
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _playTo(tester, _minor, 23, spoilerFree: true),
  );
}
