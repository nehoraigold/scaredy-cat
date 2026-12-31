import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/movies/sort_filter_sheet.dart';

import '../../fakes/sort_filter_movies.dart';
import '../app_harness.dart';
import 'movies_screen_harness.dart';
import 'sort_filter_harness.dart';

const _sortBy = SortFilterSheet.sortTitle;
const _spoilerFreeSorts = ['Default', 'A to Z', 'Newest first'];
const _fewest = 'Fewest scares';

/// Checks that nothing says "Fewest scares", on screen or not, or to a
/// screen reader.
void _expectFewestScaresNowhere() {
  expect(
    find.textContaining(_fewest, findRichText: true, skipOffstage: false),
    findsNothing,
  );
  final said = RegExp(_fewest);
  expect(find.semantics.byLabel(said), findsNothing);
  expect(find.semantics.byValue(said), findsNothing);
}

/// Chooses Fewest scares and [others], then turns Spoiler-free on.
Future<AppHarness> _chooseThenHide(
  WidgetTester tester, [
  List<String> others = const [],
]) async {
  final app = await pumpSortFilterApp(tester);
  await choose(tester, [_fewest, ...others]);
  await toggleSpoilerFree(tester, app);
  return app;
}

void main() {
  testWidgets('#364 AC-35: with spoiler-free on, Fewest scares is not '
      'offered', (tester) async {
    await pumpSortFilterApp(tester, spoilerFree: true);

    await openSortFilter(tester);

    expect(pillsUnder(tester, _sortBy), _spoilerFreeSorts);
    _expectFewestScaresNowhere();
  });

  testWidgets('#364 AC-36, AC-38: turning spoiler-free on hides a chosen '
      'Fewest scares, and off brings it back', (tester) async {
    final app = await _chooseThenHide(tester);
    expect(shownTitles(tester), SortFilterMovies.inListOrder);
    expectNothingApplied(tester);
    _expectFewestScaresNowhere();
    await openSortFilter(tester);
    expect(selectedUnder(tester, _sortBy), 'Default');
    _expectFewestScaresNowhere();
    await closeSortFilter(tester);

    await toggleSpoilerFree(tester, app);

    expect(shownTitles(tester), SortFilterMovies.byFewestScares);
    expectApplied(tester, _fewest, heading: 'All movies');
    await openSortFilter(tester);
    expect(selectedUnder(tester, _sortBy), _fewest);
  });

  testWidgets('#364 AC-37: a decade chosen with Fewest scares still applies, '
      'on its own', (tester) async {
    await _chooseThenHide(tester, ['2010s']);

    expectApplied(tester, '2010s', heading: 'Movies');
    expect(tester.getSemantics(sortFilterButton).value, '2010s');
    expect(shownTitles(tester), SortFilterMovies.from2010sInListOrder);
  });

  testWidgets('#364 AC-39: Fewest scares returns with a decade chosen while '
      'it was hidden', (tester) async {
    final app = await _chooseThenHide(tester);
    await choose(tester, ['2010s']);

    await toggleSpoilerFree(tester, app);

    expectApplied(tester, '2010s · $_fewest', heading: 'Movies');
  });

  testWidgets('#364 AC-40: Fewest scares does not return after another sort '
      'is chosen', (tester) async {
    final app = await _chooseThenHide(tester);
    await choose(tester, ['A to Z']);

    await toggleSpoilerFree(tester, app);

    expectApplied(tester, 'A to Z', heading: 'All movies');
  });

  testWidgets('#364 AC-40: Fewest scares does not return after Reset', (
    tester,
  ) async {
    final app = await _chooseThenHide(tester);
    await openSortFilter(tester);
    await tester.tap(resetButton);
    await closeSortFilter(tester);

    await toggleSpoilerFree(tester, app);

    expectNothingApplied(tester);
  });

  testWidgets('#364 AC-41: with spoiler-free on at launch, no order on offer '
      'depends on the scare counts', (tester) async {
    Future<List<List<String>>> ordersOf(AppHarness app) async {
      await openSortFilter(tester);
      final orders = <List<String>>[];
      for (final sort in pillsUnder(tester, _sortBy)) {
        await tapPill(tester, sort);
        orders.add(shownTitles(tester));
      }
      await app.unmount(tester);
      return orders;
    }

    final orders = await ordersOf(
      await pumpSortFilterApp(tester, spoilerFree: true),
    );
    final ordersWithMovedScares = await ordersOf(
      await pumpSortFilterApp(
        tester,
        movies: SortFilterMovies.withMovedScares,
        spoilerFree: true,
      ),
    );

    expect(orders, hasLength(_spoilerFreeSorts.length));
    expect(ordersWithMovedScares, orders);
  });
}
