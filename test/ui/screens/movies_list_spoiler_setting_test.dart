import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/spoiler_free_preference.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/settings/spoiler_free_row.dart';

import '../../fakes/held_read_preference_store.dart';
import '../app_harness.dart';
import '../pump_each_frame.dart';
import '../settings/display_motion_harness.dart' show shippedMenu;
import '../settings/general_harness.dart';
import 'movies_list_spoiler_harness.dart';
import 'settings_screen_harness.dart';

/// The app with the shipped Settings menu and nothing stored, its Movies
/// list already shown with counts.
Future<AppHarness> _pumpWithSettings(WidgetTester tester) async {
  final app = AppHarness(spoilerMovies)..settingsMenu = shippedMenu;
  await app.pump(tester);
  await tester.pumpAndSettle();
  expect(movieRowTexts(tester), rowsWithCounts);
  return app;
}

Future<void> _openGeneral(WidgetTester tester) async {
  await tapBarTab(tester, SettingsScreen.heading);
  await openArea(tester, GeneralArea.title);
}

Future<void> _returnToMovies(WidgetTester tester, AppHarness app) async {
  await app.systemBack(tester);
  await tapBarTab(tester, 'Movies');
}

/// Shows the app's first frame with the Spoiler-free read held back, over
/// [stored].
Future<HeldReadPreferenceStore> _pumpHeld(
  WidgetTester tester, {
  required bool? stored,
}) async {
  final store = HeldReadPreferenceStore(SpoilerFreePreference.key);
  if (stored != null) {
    await store.writeBool(SpoilerFreePreference.key, value: stored);
  }
  final app = AppHarness(spoilerMovies, preferenceStore: store);
  await tester.pumpWidget(app.build());
  expectNoScareCount();
  return store;
}

void main() {
  testWidgets('#121 AC-7: changing the setting updates the shown list both '
      'ways, without reading the movies again', (tester) async {
    final app = await _pumpWithSettings(tester);
    final readsBefore = app.reader.callCount;

    for (final expected in [rowsWithoutCounts, rowsWithCounts]) {
      await _openGeneral(tester);
      await tapSpoilerFree(tester);
      await _returnToMovies(tester, app);

      expect(movieRowTexts(tester), expected);
    }
    expect(app.reader.callCount, readsBefore);
  });

  testWidgets('#121 AC-8: five taps a frame apart end on, with no count', (
    tester,
  ) async {
    final app = await _pumpWithSettings(tester);
    await _openGeneral(tester);

    for (var tap = 0; tap < 5; tap++) {
      await tester.tap(find.text(SpoilerFreeRow.title));
      await tester.pump(oneFrame);
    }
    await tester.pumpAndSettle();
    expect(spoilerFreeValue(tester), isTrue);
    await _returnToMovies(tester, app);

    expect(movieRowTexts(tester), rowsWithoutCounts);
    expectNoScareCount();
  });

  testWidgets('#121 AC-9: with on stored, no frame shows a count before or '
      'after the read ends', (tester) async {
    final store = await _pumpHeld(tester, stored: true);
    await pumpEachFrame(tester, expectNoScareCount);
    expect(movieRowTexts(tester), rowsWithoutCounts);

    store.release();
    await pumpEachFrame(tester, expectNoScareCount);

    expect(movieRowTexts(tester), rowsWithoutCounts);
  });

  for (final stored in [null, false]) {
    testWidgets('#121 AC-10: with $stored stored, counts stay hidden until '
        'the read ends', (tester) async {
      final store = await _pumpHeld(tester, stored: stored);
      await pumpEachFrame(tester, expectNoScareCount);
      expect(movieRowTexts(tester), rowsWithoutCounts);

      store.release();
      await tester.pumpAndSettle();

      expect(movieRowTexts(tester), rowsWithCounts);
    });
  }

  testWidgets('#121 AC-11: a failed read shows the counts, as with off', (
    tester,
  ) async {
    final app = AppHarness(spoilerMovies);
    app.preferenceStore.failingReads.add(SpoilerFreePreference.key);

    await app.pump(tester);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(movieRowTexts(tester), rowsWithCounts);
  });
}
