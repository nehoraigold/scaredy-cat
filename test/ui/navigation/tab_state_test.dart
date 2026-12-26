import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../screens/movies_screen_harness.dart';
import 'tab_state_harness.dart';

final _nightTitles = [
  for (final movie in scrollableMovies)
    if (movie.title.startsWith('Night')) movie.title,
];

void main() {
  testWidgets('AC-1: the search query survives a round trip through About', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);
    await searchMovies(tester, 'haunt');

    await roundTripThroughAbout(tester);

    expect(searchFieldText(tester), 'haunt');
    expect(shownTitles(tester), [SampleMovies.haunting.title]);
  });

  testWidgets('AC-2: the scroll position survives a round trip', (
    tester,
  ) async {
    await AppHarness(scrollableMovies).pump(tester);
    await scrollMovies(tester, 400);
    final offset = moviesScrollOffset(tester);
    expect(offset, greaterThan(0));

    await roundTripThroughAbout(tester);

    expect(moviesScrollOffset(tester), offset);
    expect(find.text(scrollableMovies.first.title), findsNothing);
  });

  testWidgets('AC-4: query and scroll position survive together', (
    tester,
  ) async {
    await AppHarness(scrollableMovies).pump(tester);
    await searchMovies(tester, 'night');
    await scrollMovies(tester, 300);
    final offset = moviesScrollOffset(tester);
    expect(offset, greaterThan(0));

    await roundTripThroughAbout(tester);

    expect(moviesScrollOffset(tester), offset);
    expect(_nightTitles, containsAll(shownTitles(tester)));
    await scrollMovies(tester, -offset);
    expect(searchFieldText(tester), 'night');
  });

  testWidgets('E-1: while About shows, Movies content is not onstage', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    await tapTab(tester, 'About');

    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.byType(MoviesScreen), findsNothing);
    expect(find.text(SampleMovies.haunting.title), findsNothing);
  });

  testWidgets('E-3: a query cleared before leaving stays cleared', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);
    await searchMovies(tester, 'haunt');
    await searchMovies(tester, '');

    await roundTripThroughAbout(tester);

    expect(searchFieldText(tester), isEmpty);
    expect(shownTitles(tester), [
      for (final movie in SampleMovies.two) movie.title,
    ]);
  });

  testWidgets('E-4: a query with no matches still shows the empty state', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);
    await searchMovies(tester, 'zzz');

    await roundTripThroughAbout(tester);

    expect(searchFieldText(tester), 'zzz');
    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
  });

  testWidgets('E-5: rapid tab switching keeps the query and scroll', (
    tester,
  ) async {
    await AppHarness(scrollableMovies).pump(tester);
    await searchMovies(tester, 'night');
    await scrollMovies(tester, 300);
    final offset = moviesScrollOffset(tester);

    for (var i = 0; i < 10; i++) {
      await tester.tap(find.text('About'));
      await tester.pump();
      await tester.tap(find.text('Movies'));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(moviesScrollOffset(tester), offset);
    expect(_nightTitles, containsAll(shownTitles(tester)));
    await scrollMovies(tester, -offset);
    expect(searchFieldText(tester), 'night');
  });

  testWidgets('E-8: the bar highlights the tab that is showing', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);
    await searchMovies(tester, 'haunt');

    await tapTab(tester, 'About');
    expect(selectedTab(tester), 2);
    expect(find.byType(AboutScreen), findsOneWidget);

    await tapTab(tester, 'Movies');
    expect(selectedTab(tester), 0);
    expect(find.byType(MoviesScreen), findsOneWidget);
  });

  testWidgets('E-9: the query survives a movie route and a tab switch', (
    tester,
  ) async {
    final app = AppHarness(SampleMovies.two);
    await app.pump(tester);
    await searchMovies(tester, 'haunt');

    await app.openMovie(tester, SampleMovies.haunting.title);
    await app.systemBack(tester);
    await roundTripThroughAbout(tester);

    expect(searchFieldText(tester), 'haunt');
    expect(shownTitles(tester), [SampleMovies.haunting.title]);
  });
}
