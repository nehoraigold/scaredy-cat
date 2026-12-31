import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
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
  _expectCounts(tester);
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

/// Checks that rows show and say levels, and nothing shows a count.
void _expectLevels(WidgetTester tester) {
  expect(movieRowTexts(tester), rowsWithLevels);
  expect(movieRowLabels(tester), labelsWithLevels);
  expectNoScareCount();
}

/// Checks that rows show and say counts, and nothing shows a level.
void _expectCounts(WidgetTester tester) {
  expect(movieRowTexts(tester), rowsWithCounts);
  expect(movieRowLabels(tester), labelsWithCounts);
  expectNoScareLevel();
}

/// Pumps until nothing is animating. Every frame that has rows must show
/// levels, and none may show a count.
Future<void> _pumpLevelsEachFrame(WidgetTester tester) =>
    pumpEachFrame(tester, () {
      expectNoScareCount();
      if (find.byType(MovieRow).evaluate().isNotEmpty) {
        expect(movieRowTexts(tester), rowsWithLevels);
      }
    });

void main() {
  testWidgets('#121 AC-7, #469 AC-8: changing the setting switches the shown '
      'list between counts and levels, without reading the movies again', (
    tester,
  ) async {
    final app = await _pumpWithSettings(tester);
    final readsBefore = app.reader.callCount;

    for (final expectRows in [_expectLevels, _expectCounts]) {
      await _openGeneral(tester);
      await tapSpoilerFree(tester);
      await _returnToMovies(tester, app);

      expectRows(tester);
    }
    expect(app.reader.callCount, readsBefore);
  });

  testWidgets('#121 AC-8, #469 AC-9: five taps a frame apart end on, with '
      'levels and no count', (tester) async {
    final app = await _pumpWithSettings(tester);
    await _openGeneral(tester);

    for (var tap = 0; tap < 5; tap++) {
      await tester.tap(find.text(SpoilerFreeRow.title));
      await tester.pump(oneFrame);
    }
    await tester.pumpAndSettle();
    expect(spoilerFreeValue(tester), isTrue);
    await _returnToMovies(tester, app);

    _expectLevels(tester);
  });

  testWidgets('#121 AC-9, #469 AC-10: with on stored, every frame shows '
      'levels and no count, before and after the read ends', (tester) async {
    final store = await _pumpHeld(tester, stored: true);
    await _pumpLevelsEachFrame(tester);
    _expectLevels(tester);

    store.release();
    await _pumpLevelsEachFrame(tester);

    _expectLevels(tester);
  });

  for (final stored in [null, false]) {
    testWidgets('#121 AC-10, #469 AC-10: with $stored stored, rows show levels '
        'until the read ends, then counts', (tester) async {
      final store = await _pumpHeld(tester, stored: stored);
      await _pumpLevelsEachFrame(tester);
      _expectLevels(tester);

      store.release();
      await tester.pumpAndSettle();

      _expectCounts(tester);
    });
  }

  testWidgets('#121 AC-11, #469 AC-11: a failed read shows the counts and no '
      'level, as with off', (tester) async {
    final app = AppHarness(spoilerMovies);
    app.preferenceStore.failingReads.add(SpoilerFreePreference.key);

    await app.pump(tester);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    _expectCounts(tester);
  });
}
