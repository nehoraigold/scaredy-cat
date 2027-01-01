import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/fake_saved_movie_list_reader.dart';
import '../app_harness.dart';
import '../pull_to_refresh_driver.dart';
import '../pump_each_frame.dart';
import '../refresh_notice_driver.dart';
import 'movies_list_spoiler_harness.dart';
import 'movies_screen_harness.dart';

/// Types [query] a letter at a time, checking after each one that every
/// matching row shows its level and no count.
Future<void> _typeQuery(WidgetTester tester, String query) async {
  for (var end = 1; end <= query.length; end++) {
    final typed = query.substring(0, end);
    await searchMovies(tester, typed);
    expect(movieRowTexts(tester), [
      for (final row in rowsWithLevels)
        if (row.first.toLowerCase().contains(typed.toLowerCase())) row,
    ]);
    expectNoScareCount();
  }
}

/// Pulls to refresh, checking every frame for counts until all is still.
Future<void> _refresh(WidgetTester tester) async {
  final gesture = await PullToRefreshDriver.pull(tester);
  expectNoScareCount();
  await gesture.up();
  await pumpEachFrame(tester, expectNoScareCount);
}

/// A backend build with Spoiler-free on, refreshed once so that every movie
/// that stays changes its number of scares.
Future<AppHarness> _pumpRefreshed(WidgetTester tester) async {
  final app = await pumpSpoilerMovies(
    tester,
    stored: true,
    saved: FakeSavedMovieListReader.holding([
      movieWithScares('Alien', year: '1979', scares: 5),
      movieWithScares('Untitled Tape', scares: 15),
      movieWithScares('One Shot', year: '2001', scares: 3),
      movieWithScares('Quiet Film', year: '2018', scares: 0),
    ]),
    movies: [
      movieWithScares('New Arrival', year: '2020', scares: 20),
      movieWithScares('Alien', year: '1979', scares: 6),
      movieWithScares('Untitled Tape', scares: 14),
      movieWithScares('One Shot', year: '2001', scares: 0),
      movieWithScares('Quiet Film', year: '2018', scares: 1),
    ],
  );
  expect(movieRowTexts(tester), _rowsBeforeRefresh);
  await _refresh(tester);
  return app;
}

const _rowsBeforeRefresh = [
  ['Alien', '1979 · Tame'],
  ['Untitled Tape', 'Relentless'],
  ['One Shot', '2001 · Tame'],
  ['Quiet Film', '2018 · No jump scares'],
];
const _rowsAfterRefresh = [
  ['New Arrival', '2020 · Relentless'],
  ['Alien', '1979 · Moderate'],
  ['Untitled Tape', 'Moderate'],
  ['One Shot', '2001 · No jump scares'],
  ['Quiet Film', '2018 · Tame'],
];

void main() {
  for (final stored in [null, true]) {
    testWidgets('#121 AC-3, AC-4: with $stored stored, rows show the level '
        'instead of the count, and a movie with no scares still says '
        'so', (tester) async {
      await pumpSpoilerMovies(tester, stored: stored);

      expect(movieRowTexts(tester), rowsWithLevels);
      expectNoScareCount();
    });
  }

  testWidgets('#121 AC-5, #469 AC-6: off, the list and search results show '
      'the count and no level', (tester) async {
    await pumpSpoilerMovies(tester, stored: false);
    expect(movieRowTexts(tester), rowsWithCounts);
    expectNoScareLevel();

    await searchMovies(tester, queryMatchingAll);

    expect(movieRowTexts(tester), rowsWithCounts);
    expectNoScareLevel();
  });

  testWidgets('#121 AC-6, #469 AC-2: on, search results and the restored list '
      'show levels and no count after every keystroke', (tester) async {
    await pumpSpoilerMovies(tester, stored: true);

    for (final movie in [alien, untitledTape, quietFilm]) {
      await _typeQuery(tester, movie.title);
      expect(shownTitles(tester), [movie.title]);
    }

    await closeSearch(tester);
    expect(movieRowTexts(tester), rowsWithLevels);
    expectNoScareCount();
  });

  testWidgets('#121 AC-15, #469 AC-14: on, a row with no year opens its '
      'movie', (tester) async {
    final app = await pumpSpoilerMovies(tester, stored: true);

    await app.openMovie(tester, untitledTape.title);

    expect(
      tester.widget<MovieScreen>(find.byType(MovieScreen)).movie,
      untitledTape,
    );
  });

  testWidgets('#121 AC-16, #469 AC-12: on, a refresh updates the levels and '
      'never shows a count', (tester) async {
    await _pumpRefreshed(tester);

    expect(movieRowTexts(tester), _rowsAfterRefresh);
  });

  testWidgets('#121 AC-16, #469 AC-13: on, a failed refresh keeps the levels '
      'and never shows a count', (tester) async {
    final app = await _pumpRefreshed(tester);
    app.reader.failNext(const MovieNetworkFailure());

    await _refresh(tester);

    expect(RefreshNoticeDriver.notice, findsOneWidget);
    expect(movieRowTexts(tester), _rowsAfterRefresh);
    await tester.pump(const Duration(seconds: 8));
  });
}
