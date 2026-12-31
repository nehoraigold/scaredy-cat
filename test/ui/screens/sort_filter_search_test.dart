import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movie_search_field.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen/no_movies_view.dart';

import '../../fakes/sort_filter_movies.dart';
import 'movies_screen_harness.dart';
import 'sort_filter_harness.dart';

const _noMatchIn2010s = 'No movie from the 2010s matches.';
final _searchAllYears = find.text(NoMoviesView.searchAllYears);

void _expectPlainEmptyState() {
  expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
  expect(find.text(MoviesScreen.emptyDetail), findsOneWidget);
  expect(_searchAllYears, findsNothing);
}

void _expectNoMatchInDecade() {
  expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
  expect(find.text(_noMatchIn2010s), findsOneWidget);
  expect(_searchAllYears, findsOneWidget);
}

void main() {
  testWidgets('#364 AC-27: search looks in the chosen decade and keeps the '
      'sort', (tester) async {
    await pumpSortFilterApp(tester);
    await choose(tester, ['2010s', 'Fewest scares']);

    for (final query in ['i', '']) {
      await searchMovies(tester, query);

      expect(shownTitles(tester), SortFilterMovies.from2010sByFewestScares);
    }
  });

  testWidgets('#364 AC-28, AC-29: a choice made during search combines with '
      'the query, and outlives the search', (tester) async {
    await pumpSortFilterApp(tester);
    await searchMovies(tester, 'e');
    await openSortFilter(tester);

    await tapPill(tester, '2010s');
    await tapPill(tester, 'Fewest scares');
    expect(shownTitles(tester), ['A Quiet Place', 'The Witch']);
    expect(showMoviesLabel(tester), 'Show 2 movies');
    await closeSortFilter(tester);
    expect(searchFieldText(tester), 'e');

    await closeSearch(tester);
    expect(shownTitles(tester), SortFilterMovies.from2010sByFewestScares);

    await searchMovies(tester, 'e');
    expect(shownTitles(tester), ['A Quiet Place', 'The Witch']);
  });

  for (final closesWithBack in [false, true]) {
    testWidgets('#364 AC-30: the sheet closes the keyboard for good and keeps '
        'the search (closed with ${closesWithBack ? 'Back' : 'the button'})', (
      tester,
    ) async {
      final app = await pumpSortFilterApp(tester);
      await searchMovies(tester, 'i');
      expect(tester.testTextInput.isVisible, isTrue);

      await openSortFilter(tester);
      expect(tester.testTextInput.isVisible, isFalse);

      if (closesWithBack) {
        await app.systemBack(tester);
      } else {
        await closeSortFilter(tester);
      }

      expect(sortFilterSheet, findsNothing);
      expect(tester.testTextInput.isVisible, isFalse);
      expect(find.byType(MovieSearchField), findsOneWidget);
      expect(searchFieldText(tester), 'i');
    });
  }

  testWidgets('#364 AC-31: with Any time, a search with no match shows the '
      'plain empty state', (tester) async {
    await pumpSortFilterApp(tester);

    await searchMovies(tester, 'zzz');

    _expectPlainEmptyState();
  });

  testWidgets('#364 AC-32: Search all years drops the decade and keeps the '
      'sort and the search', (tester) async {
    await pumpSortFilterApp(tester);
    await choose(tester, ['2010s', 'Newest first']);
    await searchMovies(tester, 'alien');
    _expectNoMatchInDecade();

    await tester.tap(_searchAllYears);
    await tester.tap(_searchAllYears, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(shownTitles(tester), ['Alien']);
    expectApplied(tester, 'Newest first', heading: 'All movies');
    expect(searchFieldText(tester), 'alien');
  });

  testWidgets('#364 AC-33: Search all years with no match in any year shows '
      'the plain empty state', (tester) async {
    await pumpSortFilterApp(tester);
    await choose(tester, ['2010s']);
    await searchMovies(tester, 'zzz');

    await tester.tap(_searchAllYears);
    await tester.pumpAndSettle();

    _expectPlainEmptyState();
  });

  for (final MapEntry(key: name, value: undo) in {
    'Any time': pillFor('Any time'),
    'Reset': resetButton,
  }.entries) {
    testWidgets('#364 AC-34: the sheet stays open over an empty list, and '
        '$name brings the match back', (tester) async {
      await pumpSortFilterApp(tester);
      await searchMovies(tester, 'al');
      await openSortFilter(tester);

      await tapPill(tester, '2010s');
      expect(showMoviesLabel(tester), 'Show 0 movies');
      expect(find.text(_noMatchIn2010s), findsOneWidget);

      await tester.tap(undo);
      await tester.pumpAndSettle();
      expect(shownTitles(tester), ['Alien']);

      await tapPill(tester, '2010s');
      await closeSortFilter(tester);
      _expectNoMatchInDecade();
      expect(tester.takeException(), isNull);
    });
  }
}
