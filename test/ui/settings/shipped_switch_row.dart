import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/application/settings/keep_screen_on_preference.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/application/settings/usage_data_preference.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/crash_reports_row.dart';
import 'package:scaredy_cat/ui/settings/display_motion_area.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/settings/keep_screen_on_row.dart';
import 'package:scaredy_cat/ui/settings/spoiler_free_row.dart';
import 'package:scaredy_cat/ui/settings/usage_data_row.dart';

import '../../fakes/in_memory_preference_store.dart';
import '../app_harness.dart';
import '../screens/settings_screen_harness.dart';
import 'crash_reports_harness.dart';

/// An on/off row of the shipped Settings menu, and how to reach it.
class ShippedSwitchRow {
  const ShippedSwitchRow._({
    required this.title,
    required this.areaTitle,
    required this.preferenceKey,
    required this.confirmsTap,
    required this._type,
  });

  static const values = [
    ShippedSwitchRow._(
      title: SpoilerFreeRow.title,
      areaTitle: GeneralArea.title,
      preferenceKey: SpoilerFreePreference.key,
      confirmsTap: true,
      type: SpoilerFreeRow,
    ),
    ShippedSwitchRow._(
      title: KeepScreenOnRow.title,
      areaTitle: DisplayMotionArea.title,
      preferenceKey: KeepScreenOnPreference.key,
      confirmsTap: false,
      type: KeepScreenOnRow,
    ),
    ShippedSwitchRow._(
      title: CrashReportsRow.title,
      areaTitle: GeneralArea.title,
      preferenceKey: CrashReportsPreference.key,
      confirmsTap: false,
      type: CrashReportsRow,
    ),
    ShippedSwitchRow._(
      title: UsageDataRow.title,
      areaTitle: GeneralArea.title,
      preferenceKey: UsageDataPreference.key,
      confirmsTap: false,
      type: UsageDataRow,
    ),
  ];

  /// Inside the row's padding and the card's rounded corner.
  static const _cornerInset = Offset(10, 10);

  final String title;
  final String areaTitle;
  final String preferenceKey;

  /// Whether each flip gives one light haptic.
  final bool confirmsTap;
  final Type _type;

  Finder get finder => find.byType(_type);

  Finder get _switch =>
      find.descendant(of: finder, matching: find.byType(SettingsSwitch));

  /// Pumps the app with the menu of a build with a backend, which has every
  /// row, and only the row's value saved, as [stored], null for never chosen,
  /// then opens the row's area with the row in view.
  Future<AppHarness> open(WidgetTester tester, {bool? stored}) async {
    final store = InMemoryPreferenceStore({preferenceKey: ?stored});
    final app = AppHarness(const [], preferenceStore: store)
      ..settingsMenu = backendMenu;
    await app.pump(tester);
    await tapBarTab(tester, SettingsScreen.heading);
    await openArea(tester, areaTitle);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    return app;
  }

  /// Where a finger can land on the row, by name.
  Map<String, Offset> spots(WidgetTester tester) => {
    'title': tester.getCenter(find.text(title)),
    'switch': tester.getCenter(_switch),
    'padding': tester.getTopLeft(finder) + _cornerInset,
  };

  bool value(WidgetTester tester) =>
      tester.widget<SettingsSwitch>(_switch).value;

  Future<bool?> savedValue(AppHarness app) =>
      app.preferenceStore.readBool(preferenceKey);
}
