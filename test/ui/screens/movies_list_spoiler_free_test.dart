import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/fake_saved_movie_list_reader.dart';
import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../pull_to_refresh_driver.dart';
import '../refresh_notice_driver.dart';
import 'movies_list_spoiler_harness.dart';
import 'movies_screen_harness.dart';

/// Types [query] a letter at a time, checking for counts after each one.
Future<void> _typeQuery(WidgetTester tester, String query) async {
  for (var end = 1; end <= query.length; end++) {
    await searchMovies(tester, query.substring(0, end));
    expectNoScareCount();
  }
}

void main() {
  testWidgets('#121 AC-3, AC-4: on, rows drop the count, and a movie with no '
      'scares still says so', (tester) async {
    await pumpSpoilerMovies(tester, stored: true);

    expect(movieRowTexts(tester), rowsWithoutCounts);
    expectNoScareCount();
  });

  for (final stored in [null, false]) {
    testWidgets('#121 AC-5: with $stored stored, rows show the count', (
      tester,
    ) async {
      await pumpSpoilerMovies(tester, stored: stored);

      expect(movieRowTexts(tester), rowsWithCounts);
    });
  }

  testWidgets('#121 AC-6: on, search results and the restored list show no '
      'count after any keystroke', (tester) async {
    await pumpSpoilerMovies(tester, stored: true);

    for (final row in [
      rowsWithoutCounts[0],
      rowsWithoutCounts[2],
      rowsWithoutCounts[3],
    ]) {
      await _typeQuery(tester, row.first);
      expect(movieRowTexts(tester), [row]);
    }

    await closeSearch(tester);
    expect(movieRowTexts(tester), rowsWithoutCounts);
    expectNoScareCount();
  });

  testWidgets('#121 AC-15: on, a title-only row opens its movie', (
    tester,
  ) async {
    final app = await pumpSpoilerMovies(tester, stored: true);

    await app.openMovie(tester, untitledTape.title);

    expect(
      tester.widget<MovieScreen>(find.byType(MovieScreen)).movie,
      untitledTape,
    );
  });

  testWidgets('#121 AC-16: on, neither a good nor a failed refresh shows a '
      'count', (tester) async {
    final app = await pumpSpoilerMovies(
      tester,
      stored: true,
      saved: FakeSavedMovieListReader.holding(spoilerMovies),
    );
    final added = buildMovie(
      title: 'New Arrival',
      year: '2020',
      jumpScares: [scareAt(seconds(1)), scareAt(seconds(2))],
    );
    const refreshedRows = [
      ['New Arrival', '2020'],
      ...rowsWithoutCounts,
    ];

    app.reader.returnNext([added, ...spoilerMovies]);
    await PullToRefreshDriver.pullAndRelease(tester);
    expectNoScareCount();
    await PullToRefreshDriver.finishRefresh(tester);
    expect(movieRowTexts(tester), refreshedRows);
    expectNoScareCount();

    app.reader.failNext(const MovieNetworkFailure());
    await PullToRefreshDriver.pullAndRelease(tester);
    expect(RefreshNoticeDriver.notice, findsOneWidget);
    expect(movieRowTexts(tester), refreshedRows);
    expectNoScareCount();
    await tester.pump(const Duration(seconds: 8));
  });
}
