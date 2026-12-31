import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/movies/movie_search.dart';
import 'package:scaredy_cat/domain/movies/movies_matching_title.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/movies/movie_search_field.dart';
import 'package:scaredy_cat/ui/components/screen_parts/app_header.dart';
import 'package:scaredy_cat/ui/components/screen_parts/section_heading.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/sample_movies.dart';
import '../material_app_harness.dart';
import 'movies_screen_harness.dart';

final _alien = buildMovie(title: 'Alien');
final _hauntedHill = buildMovie(title: 'Haunted Hill');
final _three = [...SampleMovies.two, _alien];

void main() {
  testWidgets('AC-1: one MovieRow per movie, in input order', (tester) async {
    await pumpMoviesScreen(tester, _three);

    expect(shownTitles(tester), [for (final movie in _three) movie.title]);
    expect(find.byType(ElevatedButton), findsNothing);
  });

  testWidgets('AC-13, #200 AC-8: header, heading, then the first card, with '
      'no search field until search opens', (tester) async {
    await pumpMoviesScreen(tester, _three);

    final header = tester.getRect(find.byType(AppHeader));
    final heading = tester.getRect(find.byType(SectionHeading));
    final firstCard = tester.getRect(find.byType(MovieRow).first);
    expect(find.byType(MovieSearchField), findsNothing);
    expect(find.text(MoviesScreen.listHeading), findsOneWidget);
    expect(header.bottom, lessThanOrEqualTo(heading.top));
    expect(heading.bottom, lessThanOrEqualTo(firstCard.top));
  });

  testWidgets('AC-14: a query shows only matches, and clearing restores all', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, _three);

    await searchMovies(tester, 'haunt');
    expect(shownTitles(tester), [SampleMovies.haunting.title]);

    await searchMovies(tester, '');
    expect(shownTitles(tester), [for (final movie in _three) movie.title]);
  });

  testWidgets('AC-15: case and spaces filter like moviesMatchingTitle', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, _three);

    for (final query in ['HAUNT', '  quiet  ', 'aLiEn']) {
      await searchMovies(tester, query);
      expect(shownTitles(tester), [
        for (final movie in moviesMatchingTitle(_three, query)) movie.title,
      ]);
    }
  });

  testWidgets('AC-19: rapid typing shows the result of the last query', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, _three);
    await openSearch(tester);

    for (final query in ['z', 'zz', 'q', 'qu', 'h', 'ha', 'x', 'a', 'al']) {
      await tester.enterText(movieSearchInput, query);
    }
    await searchMovies(tester, 'alien');

    expect(shownTitles(tester), [_alien.title]);
  });

  testWidgets('new movies from the parent keep the current query', (
    tester,
  ) async {
    final search = MovieSearch()
      ..open()
      ..updateQuery('haunt');
    addTearDown(search.dispose);
    await pumpInMaterialApp(
      tester,
      const MoviesScreen(),
      movies: SampleMovies.two,
      movieSearch: search,
    );
    expect(shownTitles(tester), [SampleMovies.haunting.title]);

    await pumpInMaterialApp(
      tester,
      const MoviesScreen(),
      movies: [_alien, _hauntedHill],
      movieSearch: search,
    );

    expect(shownTitles(tester), [_hauntedHill.title]);
  });

  testWidgets('AC-9: MoviesScreen', (tester) async {
    await expectRendersCleanly(
      tester,
      const MoviesScreen(),
      find.text(testMovie.title),
      movies: [testMovie],
    );
  });

  testWidgets('AC-9: MoviesScreen with no movies', (tester) async {
    await expectRendersCleanly(
      tester,
      const MoviesScreen(),
      find.text(MoviesScreen.emptyTitle),
    );
  });
}
