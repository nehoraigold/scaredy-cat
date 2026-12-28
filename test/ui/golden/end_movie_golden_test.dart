import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/end_movie_button.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';
import 'golden_test_case.dart';

final _movie = movieWithScaresAt('The Haunting', [
  seconds(5),
  seconds(65),
], runtime: seconds(90));

final _longTitle = movieWithScaresAt(
  'The Night the Whole Town of Ravenmoor Heard the Bells',
  [seconds(65)],
  runtime: seconds(90),
);

/// Plays [movie] to 0:23 at [textScale].
Future<void> _play(
  WidgetTester tester,
  Movie movie, {
  double textScale = 1,
}) async {
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final app = AppHarness([movie]);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
  await watchMovie(tester);
  app.clock.tickAt(seconds(23));
  await tester.pumpAndSettle();
}

Future<void> _openSheet(WidgetTester tester, {double textScale = 1}) async {
  await _play(tester, _movie, textScale: textScale);
  await tester.tap(find.byType(EndMovieButton));
  await tester.pumpAndSettle();
}

void main() {
  testGolden(
    '#191 AC-36: a long title keeps Back, title and End in the header',
    goldenFile: 'goldens/movie_screen_end_long_title.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _play(tester, _longTitle),
  );

  testGolden(
    '#191 AC-37: the End sheet over the timer',
    goldenFile: 'goldens/movie_screen_end_sheet.png',
    pumpState: _openSheet,
  );

  testGolden(
    '#191 AC-37: the End sheet at 2x text',
    goldenFile: 'goldens/movie_screen_end_sheet_2x.png',
    pumpState: (tester) => _openSheet(tester, textScale: 2),
  );
}
