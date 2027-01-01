import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie_sort.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/movies/sort_filter_sheet.dart';
import 'package:scaredy_cat/ui/formatting/movies/sort_filter_labels.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/movie_search_button.dart';

import '../../fakes/held_read_preference_store.dart';
import '../app_harness.dart';
import '../pump_each_frame.dart';
import '../settings/general_harness.dart';
import 'movies_list_spoiler_harness.dart';
import 'movies_screen_harness.dart';
import 'sort_filter_harness.dart';

final _fewestScares = SortFilterLabels.sort(MovieSort.fewestScares);

/// Shows the app's first frame with the Spoiler-free read held back, over
/// [stored].
Future<HeldReadPreferenceStore> _pumpHeld(
  WidgetTester tester, {
  required bool? stored,
}) async {
  final store = heldSpoilerFreeStore(stored);
  final app = AppHarness(spoilerMovies, preferenceStore: store);
  await tester.pumpWidget(app.build());
  expectNoScareCount();
  return store;
}

/// Pumps until nothing is animating. Every frame that has rows must show and
/// say levels, and none may show a count or offer a sort by it.
Future<void> _pumpLevelsEachFrame(WidgetTester tester) =>
    pumpEachFrame(tester, () {
      expectNoScareCount();
      expect(find.semantics.byLabel(scareCount), findsNothing);
      expect(find.text(_fewestScares, skipOffstage: false), findsNothing);
      if (find.byType(MovieRow).evaluate().isNotEmpty) {
        expect(movieRowTexts(tester), rowsWithLevels);
      }
    });

/// Opens search and finds every movie, checking every frame on the way.
Future<void> _searchEachFrame(WidgetTester tester) async {
  await tester.tap(find.byType(MovieSearchButton));
  await _pumpLevelsEachFrame(tester);
  await tester.enterText(movieSearchInput, queryMatchingAll);
  await _pumpLevelsEachFrame(tester);
}

/// Opens the sort sheet, returns the sorts it offers and closes it.
Future<List<String>> _offeredSorts(WidgetTester tester) async {
  await openSortFilter(tester);
  final sorts = pillsUnder(tester, SortFilterSheet.sortTitle);
  await closeSortFilter(tester);
  return sorts;
}

void main() {
  for (final stored in [null, false, true]) {
    final endsOff = stored == false;

    testWidgets('#121 AC-9, AC-10, #469 AC-10, #523 AC-15: with $stored '
        'stored, every frame shows levels until the read ends, then '
        '${endsOff ? 'counts' : 'still levels'}', (tester) async {
      final store = await _pumpHeld(tester, stored: stored);
      await _pumpLevelsEachFrame(tester);
      expectRowsWithLevels(tester);

      store.release();
      if (!endsOff) await _pumpLevelsEachFrame(tester);
      await tester.pumpAndSettle();

      endsOff ? expectRowsWithCounts(tester) : expectRowsWithLevels(tester);
    });

    testWidgets('#523 AC-15: with $stored stored, search results show levels '
        'until the read ends, then ${endsOff ? 'counts' : 'still levels'}', (
      tester,
    ) async {
      final store = await _pumpHeld(tester, stored: stored);
      await _pumpLevelsEachFrame(tester);
      await _searchEachFrame(tester);
      expectRowsWithLevels(tester);

      store.release();
      if (!endsOff) await _pumpLevelsEachFrame(tester);
      await tester.pumpAndSettle();

      endsOff ? expectRowsWithCounts(tester) : expectRowsWithLevels(tester);
    });

    testWidgets('#523 AC-15: with $stored stored, $_fewestScares is offered '
        '${endsOff ? 'only once the read ends' : 'neither before nor after '
                  'the read ends'}', (tester) async {
      final store = await _pumpHeld(tester, stored: stored);
      await _pumpLevelsEachFrame(tester);
      await tester.tap(sortFilterButton);
      await _pumpLevelsEachFrame(tester);
      await closeSortFilter(tester);
      expect(await _offeredSorts(tester), isNot(contains(_fewestScares)));

      store.release();
      await tester.pumpAndSettle();

      final sorts = await _offeredSorts(tester);
      expect(sorts.contains(_fewestScares), endsOff);
    });
  }
}
