import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/sort_filter_sheet.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/sort_filter_movies.dart';
import '../navigation/tab_state_harness.dart';
import 'movies_screen_harness.dart';
import 'sort_filter_harness.dart';

const _sortBy = SortFilterSheet.sortTitle;
const _released = SortFilterSheet.decadeTitle;

const _orders = {
  'A to Z': SortFilterMovies.byTitle,
  'Newest first': SortFilterMovies.byNewest,
  'Fewest scares': SortFilterMovies.byFewestScares,
  'Default': SortFilterMovies.inListOrder,
};

void main() {
  testWidgets('#364 AC-14: at first the list is in its own order under '
      '"All movies", with a plain button', (tester) async {
    await pumpSortFilterApp(tester);

    expectNothingApplied(tester);
    expect(shownTitles(tester), SortFilterMovies.inListOrder);
  });

  testWidgets('#364 AC-15, AC-16: the sheet offers every sort and only the '
      "list's decades", (tester) async {
    await pumpSortFilterApp(tester);

    await openSortFilter(tester);

    expect(find.text('Sort and filter'), findsOneWidget);
    expect(find.text(_sortBy), findsOneWidget);
    expect(pillsUnder(tester, _sortBy), [
      'Default',
      'A to Z',
      'Newest first',
      'Fewest scares',
    ]);
    expect(selectedUnder(tester, _sortBy), 'Default');
    expect(find.text(_released), findsOneWidget);
    expect(pillsUnder(tester, _released), [
      'Any time',
      '2010s',
      '2000s',
      '1970s',
    ]);
    expect(selectedUnder(tester, _released), 'Any time');
    expect(showMoviesLabel(tester), 'Show 6 movies');
    expect(resetButton, findsOneWidget);
  });

  testWidgets('#364 AC-17: a sort applies at once behind the open sheet', (
    tester,
  ) async {
    await pumpSortFilterApp(tester);
    await openSortFilter(tester);

    for (final MapEntry(key: sort, value: titles) in _orders.entries) {
      await tapPill(tester, sort);

      expect(sortFilterSheet, findsOneWidget);
      expect(selectedUnder(tester, _sortBy), sort);
      expect(shownTitles(tester), titles, reason: sort);
    }
  });

  testWidgets('#364 AC-18: a decade limits the list and the count, and Any '
      'time brings every movie back', (tester) async {
    await pumpSortFilterApp(tester);
    await openSortFilter(tester);

    await tapPill(tester, '2010s');
    expect(shownTitles(tester), SortFilterMovies.from2010sInListOrder);
    expect(showMoviesLabel(tester), 'Show 3 movies');
    expect(headingTexts(tester).first, 'Movies');

    await tapPill(tester, '1970s');
    expect(showMoviesLabel(tester), 'Show 1 movie');

    await tapPill(tester, 'Any time');
    expect(shownTitles(tester), SortFilterMovies.inListOrder);
    expect(showMoviesLabel(tester), 'Show 6 movies');
    expectNothingApplied(tester);
  });

  testWidgets('#364 AC-19: the summary names only what is chosen', (
    tester,
  ) async {
    await pumpSortFilterApp(tester);

    await choose(tester, ['2010s']);
    expectApplied(tester, '2010s', heading: 'Movies');

    await choose(tester, ['Fewest scares']);
    expectApplied(tester, '2010s · Fewest scares', heading: 'Movies');
    expect(shownTitles(tester), SortFilterMovies.from2010sByFewestScares);

    await choose(tester, ['Newest first', 'Any time']);
    expectApplied(tester, 'Newest first', heading: 'All movies');
  });

  testWidgets('#364 AC-21: Reset clears both and keeps the sheet open', (
    tester,
  ) async {
    await pumpSortFilterApp(tester);
    await choose(tester, ['2010s', 'Newest first']);
    await openSortFilter(tester);

    // The second tap has nothing to reset.
    for (var tap = 0; tap < 2; tap++) {
      await tester.tap(resetButton);
      await tester.pumpAndSettle();

      expect(sortFilterSheet, findsOneWidget);
      expect(selectedUnder(tester, _sortBy), 'Default');
      expect(selectedUnder(tester, _released), 'Any time');
      expect(shownTitles(tester), SortFilterMovies.inListOrder);
      expectNothingApplied(tester);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('#364 AC-22: each change returns the list to the top in one '
      'frame, and the list stays the primary scroll view', (tester) async {
    await pumpSortFilterApp(
      tester,
      movies: [
        for (var i = 0; i < 40; i++)
          SortFilterMovies.withScares(
            'Film $i',
            year: '${1990 + i}',
            scares: i,
          ),
      ],
    );
    await openSortFilter(tester);
    final position = tester.state<ScrollableState>(moviesScrollable).position;

    for (final change in [
      pillFor('Newest first'),
      pillFor('2000s'),
      resetButton,
    ]) {
      position.jumpTo(120);
      await tester.pump();

      await tester.tap(change);
      await tester.pump();

      expect(moviesScrollOffset(tester), 0);
    }
    final primary = PrimaryScrollController.of(
      tester.element(find.byType(MoviesScreen)),
    );
    expect(primary.positions, contains(position));
  });
}
