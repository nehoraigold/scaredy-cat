import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/spoiler_free_preference.dart';
import 'package:scaredy_cat/ui/components/movie_row.dart';

import '../../fakes/held_read_preference_store.dart';
import '../app_harness.dart';
import 'movie_page_harness.dart';
import 'scare_reveal_harness.dart' show offsetOf;

const _frame = Duration(milliseconds: 16);

/// Pumps until nothing is animating, running [check] after every frame.
Future<void> _pumpEachFrame(WidgetTester tester, void Function() check) async {
  do {
    await tester.pump(_frame);
    check();
  } while (tester.hasRunningAnimations);
}

/// The app with the Spoiler-free read held back, over [stored].
Future<(AppHarness, HeldReadPreferenceStore)> _pumpHeld(
  WidgetTester tester, {
  required bool? stored,
}) async {
  final store = HeldReadPreferenceStore(SpoilerFreePreference.key);
  if (stored != null) {
    await store.writeBool(SpoilerFreePreference.key, value: stored);
  }
  final app = AppHarness([mixedMovie], preferenceStore: store);
  await app.pump(tester);
  return (app, store);
}

Future<void> _tapMovie(WidgetTester tester) =>
    tester.tap(find.widgetWithText(MovieRow, mixedMovie.title));

void main() {
  testWidgets('#422 AC-26: with on stored, no frame shows a spoiler before '
      'or after the read ends', (tester) async {
    final (_, store) = await _pumpHeld(tester, stored: true);

    await _tapMovie(tester);
    await _pumpEachFrame(tester, expectSpoilerFreeLook);
    store.release();
    await _pumpEachFrame(tester, expectSpoilerFreeLook);

    expectSpoilerFreeLook();
    expect(find.textContaining(digits), findsNothing);
  });

  for (final stored in [null, false]) {
    testWidgets('#422 AC-27: with $stored stored, the open page switches to '
        'the counts and an open list once the read ends', (tester) async {
      final (_, store) = await _pumpHeld(tester, stored: stored);
      await _tapMovie(tester);
      await _pumpEachFrame(tester, expectSpoilerFreeLook);

      store.release();
      await tester.pumpAndSettle();

      expectFullLook();
      expect(rowTexts(tester), mixedRowsWithTimes);
      expect(offsetOf(tester), 0);
    });
  }

  testWidgets('#422 AC-28: with off, the first page opened after startup '
      'never shows the level card', (tester) async {
    await AppHarness([mixedMovie]).pump(tester);
    await tester.pumpAndSettle();

    await _tapMovie(tester);
    await _pumpEachFrame(tester, expectFullLook);

    expectFullLook();
  });
}
