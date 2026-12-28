import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/reduce_motion_preference.dart';
import 'package:scaredy_cat/application/settings_save_status.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/domain/preference_store.dart';
import 'package:scaredy_cat/ui/components/settings_area_row.dart';
import 'package:scaredy_cat/ui/components/settings_switch.dart';
import 'package:scaredy_cat/ui/settings/display_motion_area.dart';
import 'package:scaredy_cat/ui/settings/reduce_motion_override.dart';
import 'package:scaredy_cat/ui/settings/reduce_motion_row.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/settings/settings_platform.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../app_harness.dart';
import '../screens/settings_screen_harness.dart';

/// The menu the app ships, as built on Android.
final shippedMenu = SettingsMenu.of(
  settingsAreaBuilders,
  const SettingsPlatform(platform: TargetPlatform.android, isWeb: false),
);

/// Pumps the app with the shipped menu and, unless [stored] is null, that
/// choice already saved, then opens the Settings tab.
Future<AppHarness> pumpShippedSettings(
  WidgetTester tester, {
  bool? stored,
  List<Movie> movies = const [],
}) async {
  final app = AppHarness(movies)..settingsMenu = shippedMenu;
  if (stored != null) {
    await app.preferenceStore.writeBool(
      ReduceMotionPreference.key,
      value: stored,
    );
  }
  await app.pump(tester);
  await tapBarTab(tester, 'Settings');
  return app;
}

/// [pumpShippedSettings], then opens Display & Motion.
Future<AppHarness> pumpDisplayMotion(
  WidgetTester tester, {
  bool? stored,
}) async {
  final app = await pumpShippedSettings(tester, stored: stored);
  await openArea(tester, DisplayMotionArea.title);
  return app;
}

/// Taps the Reduce motion row and settles.
Future<void> tapReduceMotion(WidgetTester tester) async {
  await tester.tap(find.text(ReduceMotionRow.title));
  await tester.pumpAndSettle();
}

/// [matching] inside the Reduce motion row, apart from the area's other rows.
Finder inReduceMotionRow(Finder matching) =>
    find.descendant(of: find.byType(ReduceMotionRow), matching: matching);

/// The Reduce motion switch's value.
bool switchValue(WidgetTester tester) => tester
    .widget<SettingsSwitch>(inReduceMotionRow(find.byType(SettingsSwitch)))
    .value;

/// What `AppMotion` says at the first widget [finder] matches.
bool isReducedAt(WidgetTester tester, Finder finder) =>
    AppMotion.isReduced(tester.element(finder.first));

/// The Display & Motion menu row's summary.
String? displayMotionSummary(WidgetTester tester) => tester
    .widget<SettingsAreaRow>(
      find.widgetWithText(SettingsAreaRow, DisplayMotionArea.title),
    )
    .summary;

ReduceMotionPreference preferenceOf(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<ReduceMotionPreference>();

/// Only the row under the override, over [store], without the rest of the
/// app. [textDirection] wraps the row.
Future<void> pumpBareRow(
  WidgetTester tester,
  PreferenceStore store, {
  TextDirection textDirection = TextDirection.ltr,
}) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsSaveStatus()),
        ChangeNotifierProvider(
          create: (_) {
            final preference = ReduceMotionPreference(store);
            unawaited(preference.load());
            return preference;
          },
        ),
      ],
      child: MaterialApp(
        builder: (_, child) => ReduceMotionOverride(child: child),
        home: Scaffold(
          body: Directionality(
            textDirection: textDirection,
            child: const ReduceMotionRow(),
          ),
        ),
      ),
    ),
  );
}
