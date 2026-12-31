import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie_load_failure.dart';
import 'package:scaredy_cat/ui/components/sort_filter_sheet.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/pending_movie_reader.dart';
import '../../fakes/sort_filter_movies.dart';
import '../app_harness.dart';
import '../main_screen_harness.dart';
import '../navigation/tab_state_harness.dart';
import '../navigation/tab_swipe_harness.dart';
import 'movies_screen_harness.dart';
import 'sort_filter_harness.dart';

/// Every way to close the sheet, by name.
final _closings = <String, Future<void> Function(WidgetTester tester)>{
  'Show N movies': (tester) => tester.tap(showMoviesButton),
  'a scrim tap': (tester) => tester.tapAt(const Offset(10, 10)),
  'a swipe down': (tester) => tester.timedDrag(
    find.text(SortFilterSheet.heading),
    Offset(0, tester.getSize(sortFilterSheet).height),
    const Duration(seconds: 1),
  ),
  'system Back': (tester) => tester.binding.handlePopRoute(),
};

/// Every way to leave Movies for Settings and come back, by name.
final _tabTrips = <String, Future<void> Function(WidgetTester tester)>{
  'taps': roundTripThroughSettings,
  'swipes': (tester) async {
    await slowSwipe(tester, -0.8);
    expect(shownTabs(), ['Settings']);
    await slowSwipe(tester, 0.8);
  },
};

const _choice = ['2010s', 'Fewest scares'];

void _expectChoiceKept(WidgetTester tester) {
  expectApplied(tester, '2010s · Fewest scares', heading: 'Movies');
  expect(shownTitles(tester), SortFilterMovies.from2010sByFewestScares);
}

void main() {
  for (final MapEntry(key: name, value: close) in _closings.entries) {
    testWidgets('#364 AC-20: closing the sheet with $name keeps the choice', (
      tester,
    ) async {
      await pumpSortFilterApp(tester);
      await openSortFilter(tester);
      for (final label in _choice) {
        await tapPill(tester, label);
      }

      await close(tester);
      await tester.pumpAndSettle();

      expect(sortFilterSheet, findsNothing);
      expect(find.byType(MoviesScreen), findsOneWidget);
      _expectChoiceKept(tester);
    });
  }

  testWidgets('#364 AC-23: a row of a sorted list opens its own movie, and '
      'Back keeps the choice', (tester) async {
    final app = await pumpSortFilterApp(tester);
    await choose(tester, _choice);

    await app.openMovie(tester, 'A Quiet Place');
    expect(
      tester.widget<MovieScreen>(find.byType(MovieScreen)).movie,
      SortFilterMovies.quietPlace,
    );

    await app.systemBack(tester);
    _expectChoiceKept(tester);
  });

  for (final MapEntry(key: name, value: travel) in _tabTrips.entries) {
    testWidgets('#364 AC-24: going to Settings and back with $name keeps the '
        'choice', (tester) async {
      await pumpSortFilterApp(tester);
      await choose(tester, _choice);

      await travel(tester);

      expect(shownTabs(), ['Movies']);
      _expectChoiceKept(tester);
    });
  }

  testWidgets('#364 AC-25: a new launch starts with nothing chosen', (
    tester,
  ) async {
    final app = await pumpSortFilterApp(tester);
    await choose(tester, _choice);

    await app.remount(tester);
    await tester.pumpAndSettle();

    expectNothingApplied(tester);
    expect(shownTitles(tester), SortFilterMovies.inListOrder);
  });

  testWidgets('#364 AC-26: there is no button while the list loads', (
    tester,
  ) async {
    final reader = PendingMovieReader();
    await tester.pumpWidget(MainScreenHarness(reader));
    expect(sortFilterButton, findsNothing);

    reader.complete(SortFilterMovies.all);
    await tester.pumpAndSettle();

    expectNothingApplied(tester);
  });

  testWidgets('#364 AC-26: after a failed load the button comes with a good '
      'retry', (tester) async {
    final reader = FakeMovieReader.failing(const MovieNetworkFailure());
    await AppHarness.reading(reader).pump(tester);
    await tester.pumpAndSettle();
    expect(sortFilterButton, findsNothing);

    reader.returnNext(SortFilterMovies.all);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expectNothingApplied(tester);
  });
}
