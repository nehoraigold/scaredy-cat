import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';

import '../../fakes/held_read_preference_store.dart';
import '../app_harness.dart';
import '../pump_each_frame.dart';
import '../settings/general_harness.dart';
import 'movie_page_harness.dart';
import 'scare_reveal_harness.dart' show offsetOf;

/// Opens the movie page with the Spoiler-free read held back, over [stored],
/// checking every frame for spoilers.
Future<HeldReadPreferenceStore> _openWhileReading(
  WidgetTester tester, {
  required bool? stored,
}) async {
  final store = heldSpoilerFreeStore(stored);
  await AppHarness([mixedMovie], preferenceStore: store).pump(tester);
  await _tapMovie(tester);
  await pumpEachFrame(tester, expectSpoilerFreeLook);
  return store;
}

Future<void> _tapMovie(WidgetTester tester) =>
    tester.tap(find.widgetWithText(MovieRow, mixedMovie.title));

void main() {
  for (final stored in [null, true]) {
    testWidgets('#422 AC-26, #523 AC-16: with $stored stored, no frame shows a '
        'spoiler before or after the read ends', (tester) async {
      final store = await _openWhileReading(tester, stored: stored);

      store.release();
      await pumpEachFrame(tester, expectSpoilerFreeLook);

      expectSpoilerFreeLook();
      expect(find.textContaining(digits), findsNothing);
    });
  }

  testWidgets('#422 AC-27, #523 AC-16: with off stored, the open page switches '
      'to the counts and an open list once the read ends', (tester) async {
    final store = await _openWhileReading(tester, stored: false);

    store.release();
    await tester.pumpAndSettle();

    expectFullLook();
    expect(rowTexts(tester), mixedRowsWithTimes);
    expect(offsetOf(tester), 0);
  });

  testWidgets('#422 AC-28: with off, the first page opened after startup '
      'never shows the level card', (tester) async {
    await AppHarness([mixedMovie]).pump(tester);
    await tester.pumpAndSettle();

    await _tapMovie(tester);
    await pumpEachFrame(tester, expectFullLook);

    expectFullLook();
  });
}
