import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_menu_button.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';
import 'golden_scare_description.dart';
import 'golden_test_case.dart';

final _movie = movieWithScaresAt(
  'The Haunting',
  [seconds(5), seconds(65)],
  runtime: seconds(90),
  description: goldenScareDescription,
);

final _longTitle = movieWithScaresAt(
  'The Night the Whole Town of Ravenmoor Heard the Bells',
  [seconds(65)],
  runtime: seconds(90),
  description: goldenScareDescription,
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
  await _openMenu(tester);
  await tester.tap(find.byType(EndMovieMenuButton));
  await tester.pumpAndSettle();
}

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.byType(EndMovieMenuButton));
  await tester.pumpAndSettle();
}

void main() {
  testGolden(
    '#191 AC-36: a long title keeps Back, title and "…" in the header',
    goldenFile: 'goldens/movie_screen_end_long_title.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _play(tester, _longTitle),
  );

  testGolden(
    '#312 AC-13: the timer with the menu closed',
    goldenFile: 'goldens/movie_screen_menu_closed.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) => _play(tester, _movie),
  );

  testGolden(
    '#312 AC-13: the timer with the menu open',
    goldenFile: 'goldens/movie_screen_menu_open.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) async {
      await _play(tester, _movie);
      await _openMenu(tester);
    },
  );

  testGolden(
    '#312 AC-13: a long title with the menu open',
    goldenFile: 'goldens/movie_screen_menu_open_long_title.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) async {
      await _play(tester, _longTitle);
      await _openMenu(tester);
    },
  );

  testGolden(
    '#191 AC-37, #312 AC-13: the End sheet over an open menu',
    goldenFile: 'goldens/movie_screen_end_sheet.png',
    pumpState: _openSheet,
  );

  testGolden(
    '#191 AC-37: the End sheet at 2x text',
    goldenFile: 'goldens/movie_screen_end_sheet_2x.png',
    pumpState: (tester) => _openSheet(tester, textScale: 2),
  );
}
