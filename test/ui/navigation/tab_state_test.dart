import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../screens/movies_screen_harness.dart';
import 'tab_state_harness.dart';

final _allTwoTitles = [for (final movie in SampleMovies.two) movie.title];

// Since #200 the tab bar is hidden while search is open, and closing search
// clears the query, so a query can no longer be carried across tabs.
void main() {
  testWidgets('AC-1: search hides the tabs, so no tab switch can drop the '
      'query; closing it brings them back with the full list', (tester) async {
    await AppHarness(SampleMovies.two).pump(tester);
    await searchMovies(tester, 'haunt');

    expect(find.byType(GlassTabBar), findsNothing);
    expect(shownTitles(tester), [SampleMovies.haunting.title]);

    await closeSearch(tester);
    await roundTripThroughSettings(tester);

    expect(shownTitles(tester), _allTwoTitles);
  });

  testWidgets('AC-2: the scroll position survives a round trip', (
    tester,
  ) async {
    await AppHarness(scrollableMovies).pump(tester);
    await scrollMovies(tester, 400);
    final offset = moviesScrollOffset(tester);
    expect(offset, greaterThan(0));

    await roundTripThroughSettings(tester);

    expect(moviesScrollOffset(tester), offset);
    expect(find.text(scrollableMovies.first.title).hitTestable(), findsNothing);
  });

  testWidgets('AC-4: query and scroll position survive a movie route', (
    tester,
  ) async {
    final app = AppHarness(scrollableMovies);
    await app.pump(tester);
    await searchMovies(tester, 'night');
    await scrollMovies(tester, 300);
    final offset = moviesScrollOffset(tester);
    expect(offset, greaterThan(0));

    final visible = find.byType(MovieRow).hitTestable().first;
    await app.openMovie(tester, tester.widget<MovieRow>(visible).movie.title);
    await app.systemBack(tester);

    expect(moviesScrollOffset(tester), offset);
    expect(searchFieldText(tester), 'night');
  });

  testWidgets('E-1: while Settings shows, Movies content is not onstage', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    await tapTab(tester, 'Settings');

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(MoviesScreen), findsNothing);
    expect(find.text(SampleMovies.haunting.title), findsNothing);
  });

  testWidgets('E-3: a closed search stays cleared after a round trip', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);
    await searchMovies(tester, 'haunt');
    await closeSearch(tester);

    await roundTripThroughSettings(tester);
    await searchMovies(tester, '');

    expect(searchFieldText(tester), isEmpty);
    expect(shownTitles(tester), _allTwoTitles);
  });

  testWidgets('E-4: closing a search with no matches brings the list back', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);
    await searchMovies(tester, 'zzz');
    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);

    await closeSearch(tester);

    expect(find.text(MoviesScreen.emptyTitle), findsNothing);
    expect(shownTitles(tester), _allTwoTitles);
  });

  testWidgets('E-5: rapid tab switching keeps the scroll', (tester) async {
    await AppHarness(scrollableMovies).pump(tester);
    await scrollMovies(tester, 300);
    final offset = moviesScrollOffset(tester);

    for (var i = 0; i < 10; i++) {
      await tester.tap(find.text('Settings'));
      await tester.pump();
      await tester.tap(find.text('Movies'));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(moviesScrollOffset(tester), offset);
  });

  testWidgets('E-8: the bar highlights the tab that is showing', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    await tapTab(tester, 'Settings');
    expect(selectedTab(tester), 1);
    expect(find.byType(SettingsScreen), findsOneWidget);

    await tapTab(tester, 'Movies');
    expect(selectedTab(tester), 0);
    expect(find.byType(MoviesScreen), findsOneWidget);
  });

  testWidgets('E-9, #200 AC-19: the open search and its query survive a '
      'movie route', (tester) async {
    final app = AppHarness(SampleMovies.two);
    await app.pump(tester);
    await searchMovies(tester, 'haunt');

    await app.openMovie(tester, SampleMovies.haunting.title);
    await app.systemBack(tester);

    expect(searchFieldText(tester), 'haunt');
    expect(shownTitles(tester), [SampleMovies.haunting.title]);
  });
}
