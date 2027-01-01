import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/settings/spoiler_free_row.dart';

import '../../fakes/held_read_preference_store.dart';
import '../../fakes/in_memory_preference_store.dart';
import '../app_harness.dart';
import '../pump_each_frame.dart';
import '../screens/movie_page_harness.dart';
import '../screens/movies_list_spoiler_harness.dart' show movieRowTexts;
import '../screens/settings_screen_harness.dart';
import 'display_motion_harness.dart';
import 'general_harness.dart';

AppHarness _app(InMemoryPreferenceStore store) =>
    AppHarness([mixedMovie], preferenceStore: store)
      ..settingsMenu = shippedMenu;

/// Opens General, on the app over [store], while the choice is still read.
Future<AppHarness> _openGeneralWhileReading(
  WidgetTester tester,
  HeldReadPreferenceStore store,
) async {
  final app = _app(store);
  await app.pump(tester);
  await tapBarTab(tester, SettingsScreen.heading);
  await pumpEachFrame(
    tester,
    () => expect(generalSummary(tester), SpoilerFreeRow.title),
  );
  await openArea(tester, GeneralArea.title);
  await pumpEachFrame(tester, () => expect(spoilerFreeValue(tester), isTrue));
  return app;
}

/// From the Movies tab, checks that the list, the Movie page, the General
/// summary and the switch agree that Spoiler-free is on or off.
Future<void> _expectEverywhere(
  WidgetTester tester,
  AppHarness app, {
  required bool isOn,
}) async {
  expect(movieRowTexts(tester), [
    [mixedMovie.title, isOn ? 'Tame' : '3 jump scares'],
  ]);
  await app.openMovie(tester, mixedMovie.title);
  isOn ? expectSpoilerFreeLook() : expectFullLook();
  await app.systemBack(tester);
  await tapBarTab(tester, SettingsScreen.heading);
  expect(generalSummary(tester), isOn ? SpoilerFreeRow.title : null);
  await openArea(tester, GeneralArea.title);
  expect(spoilerFreeValue(tester), isOn);
  await app.systemBack(tester);
}

void main() {
  for (final stored in [null, false, true]) {
    testWidgets('#523 AC-13: when only the read of $stored fails, Spoiler-free '
        'is on and other settings still apply', (tester) async {
      final store = InMemoryPreferenceStore({
        SpoilerFreePreference.key: ?stored,
        WarningLeadTimePreference.key:
            WarningLeadTime.tenSeconds.duration.inSeconds,
      })..failingReads.add(SpoilerFreePreference.key);
      final app = _app(store);

      await app.pump(tester);
      await tester.pumpAndSettle();

      await _expectEverywhere(tester, app, isOn: true);
      expect(
        find.widgetWithText(SettingsAreaRow, '10 s before'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    final endsOn = stored ?? true;
    testWidgets('#523 AC-18: with $stored stored, General shows on until the '
        'read ends, then ${endsOn ? 'still on' : 'off'}', (tester) async {
      final store = heldSpoilerFreeStore(stored);
      final app = await _openGeneralWhileReading(tester, store);

      store.release();
      if (endsOn) {
        await pumpEachFrame(
          tester,
          () => expect(spoilerFreeValue(tester), isTrue),
        );
      }
      await tester.pumpAndSettle();

      expect(spoilerFreeValue(tester), endsOn);
      await app.systemBack(tester);
      expect(generalSummary(tester), endsOn ? SpoilerFreeRow.title : null);
    });
  }

  testWidgets('#523 AC-14: a saved off applies again once a restart can read '
      'it', (tester) async {
    final store = spoilerFreeStore(false)
      ..failingReads.add(SpoilerFreePreference.key);
    final app = _app(store);
    await app.pump(tester);
    await tester.pumpAndSettle();
    await _expectEverywhere(tester, app, isOn: true);

    store.failingReads.clear();
    await app.remount(tester);
    await tester.pumpAndSettle();

    await _expectEverywhere(tester, app, isOn: false);
  });

  for (final stored in [null, true]) {
    for (final taps in [1, 2]) {
      final endsOn = taps.isEven;
      testWidgets('#523 AC-19: with $stored stored, $taps quick '
          '${taps == 1 ? 'tap' : 'taps'} before the read ends '
          '${endsOn ? 'keep it on' : 'turn it off'} for good', (tester) async {
        final store = heldSpoilerFreeStore(stored);
        await _openGeneralWhileReading(tester, store);

        for (var tap = 0; tap < taps; tap++) {
          await tester.tap(find.text(SpoilerFreeRow.title));
          await tester.pump();
        }
        expect(spoilerFreeValue(tester), endsOn);
        store.release();
        await tester.pumpAndSettle();

        expect(spoilerFreeValue(tester), endsOn);
        expect(await store.readBool(SpoilerFreePreference.key), endsOn);
      });
    }
  }
}
