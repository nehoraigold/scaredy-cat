import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/movies/sort_filter_sheet.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/fake_saved_movie_list_reader.dart';
import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../../fakes/sort_filter_movies.dart';
import '../app_harness.dart';
import '../navigation/now_playing_harness.dart';
import '../pull_to_refresh_driver.dart';
import '../watch_movie.dart';
import 'movies_screen_harness.dart';
import 'sort_filter_harness.dart';

const _released = SortFilterSheet.decadeTitle;

final _from2020 = SortFilterMovies.withScares('Host', year: '2020', scares: 9);
final _from2019 = SortFilterMovies.withScares('Us', year: '2019', scares: 9);
final List<Movie> _withNewMovies = [
  ...SortFilterMovies.all,
  _from2020,
  _from2019,
];
final List<Movie> _withoutAlien = [...SortFilterMovies.all]
  ..remove(SortFilterMovies.alien);

/// A backend build that shows [SortFilterMovies.all] and whose next download
/// returns [next].
Future<AppHarness> _pumpBackendApp(WidgetTester tester, List<Movie> next) =>
    pumpSortFilterApp(
      tester,
      movies: next,
      saved: FakeSavedMovieListReader.holding(SortFilterMovies.all),
    );

Future<void> _pullToRefresh(WidgetTester tester) async {
  await PullToRefreshDriver.pullAndRelease(tester);
  await PullToRefreshDriver.finishRefresh(tester);
}

void main() {
  testWidgets('#364 AC-42, AC-45: a pull keeps the choice and applies it to '
      'the new movies', (tester) async {
    await _pumpBackendApp(tester, _withNewMovies);
    await choose(tester, ['Newest first', '2010s']);
    expect(shownTitles(tester), SortFilterMovies.byNewest.take(3));

    await _pullToRefresh(tester);

    expect(shownTitles(tester), [
      _from2019.title,
      ...SortFilterMovies.byNewest.take(3),
    ]);
    expectApplied(tester, '2010s · Newest first', heading: 'Movies');
    await openSortFilter(tester);
    expect(pillsUnder(tester, _released).take(3), [
      'Any time',
      '2020s',
      '2010s',
    ]);
  });

  testWidgets('#364 AC-43: a decade that a refresh removes goes back to Any '
      'time', (tester) async {
    await _pumpBackendApp(tester, _withoutAlien);
    await choose(tester, ['1970s']);
    expect(shownTitles(tester), ['Alien']);

    await _pullToRefresh(tester);

    expect(shownTitles(tester), SortFilterMovies.titlesOf(_withoutAlien));
    expectNothingApplied(tester);
    await openSortFilter(tester);
    expect(selectedUnder(tester, _released), 'Any time');
    expect(pillFor('1970s'), findsNothing);
  });

  testWidgets('#364 AC-44: an automatic refresh updates the open sheet and '
      'the list behind it', (tester) async {
    final app = await _pumpBackendApp(tester, _withNewMovies);
    await openSortFilter(tester);
    expect(showMoviesLabel(tester), 'Show 6 movies');

    await app.reopenAfter(tester, const Duration(hours: 1));
    await tester.pumpAndSettle();

    expect(showMoviesLabel(tester), 'Show 8 movies');
    expect(pillsUnder(tester, _released), contains('2020s'));
    expect(shownTitles(tester), SortFilterMovies.titlesOf(_withNewMovies));
    expect(tester.takeException(), isNull);
  });

  testWidgets('#364 AC-45: a failed refresh keeps the list and the choice', (
    tester,
  ) async {
    final app = await _pumpBackendApp(tester, SortFilterMovies.all);
    await choose(tester, ['2010s', 'Fewest scares']);
    app.reader.failNext(const MovieNetworkFailure());

    await _pullToRefresh(tester);

    expect(shownTitles(tester), SortFilterMovies.from2010sByFewestScares);
    expectApplied(tester, '2010s · Fewest scares', heading: 'Movies');
    // Lets the failure notice time out.
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
  });

  testWidgets('#364 AC-46: a playing movie outside the decade keeps its bar '
      'and warns once under the open sheet', (tester) async {
    final playing = buildMovie(
      title: 'Old Film',
      year: '1979',
      jumpScares: [scareAt(seconds(5)), scareAt(seconds(4000))],
    );
    final app = await pumpSortFilterApp(
      tester,
      movies: [playing, SortFilterMovies.witch],
    );
    await app.openMovie(tester, playing.title);
    await watchMovie(tester);
    await app.systemBack(tester);

    await openSortFilter(tester);
    await tapPill(tester, '2010s');
    app.clock.tickAt(seconds(5));
    await tester.pump();
    expect(app.alert.warned, [playing.jumpScares.first]);
    await closeSortFilter(tester);

    expect(shownTitles(tester), ['The Witch']);
    await tapBar(tester);
    expect(tester.widget<MovieScreen>(find.byType(MovieScreen)).movie, playing);
    expect(app.alert.warned, hasLength(1));
  });
}
