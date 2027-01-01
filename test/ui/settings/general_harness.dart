import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/settings/spoiler_free_row.dart';

import '../../fakes/held_read_preference_store.dart';
import '../../fakes/in_memory_preference_store.dart';
import '../app_harness.dart';
import '../screens/settings_screen_harness.dart';
import 'display_motion_harness.dart';

/// Pumps the app with the shipped menu and Spoiler-free saved as [stored],
/// null for never chosen, then opens the Settings tab.
Future<AppHarness> pumpGeneralMenu(
  WidgetTester tester, {
  bool? stored,
  List<Movie> movies = const [],
}) async {
  final app = AppHarness(movies, preferenceStore: spoilerFreeStore(stored))
    ..settingsMenu = shippedMenu;
  await app.pump(tester);
  await tapBarTab(tester, SettingsScreen.heading);
  return app;
}

/// [pumpGeneralMenu], then opens General.
Future<AppHarness> pumpGeneral(
  WidgetTester tester, {
  bool? stored,
  List<Movie> movies = const [],
}) async {
  final app = await pumpGeneralMenu(tester, stored: stored, movies: movies);
  await openArea(tester, GeneralArea.title);
  return app;
}

/// A store with only the Spoiler-free choice saved as [stored], or nothing at
/// all when it's null, as on a fresh install.
InMemoryPreferenceStore spoilerFreeStore(bool? stored) =>
    InMemoryPreferenceStore({SpoilerFreePreference.key: ?stored});

/// [spoilerFreeStore] that holds back the read of the choice until released.
HeldReadPreferenceStore heldSpoilerFreeStore(bool? stored) =>
    HeldReadPreferenceStore(SpoilerFreePreference.key, {
      SpoilerFreePreference.key: ?stored,
    });

/// Saves the choice in [app]'s store, as an earlier run would have.
Future<void> storeSpoilerFree(AppHarness app, {required bool value}) =>
    app.preferenceStore.writeBool(SpoilerFreePreference.key, value: value);

/// Taps the Spoiler-free row and settles.
Future<void> tapSpoilerFree(WidgetTester tester) async {
  await tester.tap(find.text(SpoilerFreeRow.title));
  await tester.pumpAndSettle();
}

final spoilerFreeSwitch = find.descendant(
  of: find.byType(SpoilerFreeRow),
  matching: find.byType(SettingsSwitch),
);

/// The Spoiler-free switch's value.
bool spoilerFreeValue(WidgetTester tester) =>
    tester.widget<SettingsSwitch>(spoilerFreeSwitch).value;

/// The General menu row's summary.
String? generalSummary(WidgetTester tester) => tester
    .widget<SettingsAreaRow>(
      find.widgetWithText(SettingsAreaRow, GeneralArea.title),
    )
    .summary;
