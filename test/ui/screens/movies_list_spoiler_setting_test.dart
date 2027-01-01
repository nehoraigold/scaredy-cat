import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/settings/spoiler_free_row.dart';

import '../app_harness.dart';
import '../pump_each_frame.dart';
import '../settings/display_motion_harness.dart' show shippedMenu;
import '../settings/general_harness.dart';
import 'movies_list_spoiler_harness.dart';
import 'settings_screen_harness.dart';

/// The app with the shipped Settings menu and off stored, its Movies list
/// already shown with counts.
Future<AppHarness> _pumpWithSettings(WidgetTester tester) async {
  final app = AppHarness(spoilerMovies)..settingsMenu = shippedMenu;
  await app.pump(tester);
  await tester.pumpAndSettle();
  expectRowsWithCounts(tester);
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

void main() {
  testWidgets('#121 AC-7, #469 AC-8: changing the setting switches the shown '
      'list between counts and levels, without reading the movies again', (
    tester,
  ) async {
    final app = await _pumpWithSettings(tester);
    final readsBefore = app.reader.callCount;

    for (final expectRows in [expectRowsWithLevels, expectRowsWithCounts]) {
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

    expectRowsWithLevels(tester);
  });

  testWidgets('#121 AC-11, #469 AC-11: a failed read shows the levels and no '
      'count, as with on', (tester) async {
    final app = AppHarness(spoilerMovies);
    app.preferenceStore.failingReads.add(SpoilerFreePreference.key);

    await app.pump(tester);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expectRowsWithLevels(tester);
  });
}
