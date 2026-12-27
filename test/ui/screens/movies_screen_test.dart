import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/movies_matching_title.dart';
import 'package:scaredy_cat/ui/components/movie_card.dart';
import 'package:scaredy_cat/ui/components/movie_search_field.dart';
import 'package:scaredy_cat/ui/components/section_heading.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/sample_movies.dart';
import '../material_app_harness.dart';
import 'movies_screen_harness.dart';

const _alien = Movie(title: 'Alien', jumpScares: []);
const _hauntedHill = Movie(title: 'Haunted Hill', jumpScares: []);
const _three = [...SampleMovies.two, _alien];

void main() {
  testWidgets('AC-1: one MovieCard per movie, in input order', (tester) async {
    await pumpMoviesScreen(tester, _three);

    expect(shownTitles(tester), [for (final movie in _three) movie.title]);
    expect(find.byType(ElevatedButton), findsNothing);
  });

  testWidgets('AC-13: search field, then heading, then the first card', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, _three);

    final search = tester.getRect(find.byType(MovieSearchField));
    final heading = tester.getRect(find.byType(SectionHeading));
    final firstCard = tester.getRect(find.byType(MovieCard).first);
    expect(find.text(MovieSearchField.hint), findsOneWidget);
    expect(find.text(MoviesScreen.listHeading), findsOneWidget);
    expect(search.bottom, lessThanOrEqualTo(heading.top));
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

    for (final query in ['z', 'zz', 'q', 'qu', 'h', 'ha', 'x', 'a', 'al']) {
      await tester.enterText(find.byType(SearchBar), query);
    }
    await searchMovies(tester, 'alien');

    expect(shownTitles(tester), [_alien.title]);
  });

  testWidgets('new movies from the parent keep the current query', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, SampleMovies.two);
    await searchMovies(tester, 'haunt');

    await pumpMoviesScreen(tester, [_alien, _hauntedHill]);

    expect(shownTitles(tester), [_hauntedHill.title]);
  });

  testWidgets('AC-9: MoviesScreen', (tester) async {
    await expectRendersCleanly(
      tester,
      const MoviesScreen([testMovie]),
      find.text(testMovie.title),
    );
  });

  testWidgets('AC-9: MoviesScreen with no movies', (tester) async {
    await expectRendersCleanly(
      tester,
      const MoviesScreen([]),
      find.text(MoviesScreen.emptyTitle),
    );
  });
}
