import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/ui/components/choices/choice_selector.dart';
import 'package:scaredy_cat/ui/components/choices/choice_selector_option.dart';
import 'package:scaredy_cat/ui/components/choices/sliding_pill.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/settings/display_motion_area.dart';
import 'package:scaredy_cat/ui/settings/reduce_motion_override.dart';
import 'package:scaredy_cat/ui/settings/reduce_motion_selector_row.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/settings_platforms.dart';
import '../app_harness.dart';
import '../screens/settings_screen_harness.dart';

/// The menu the app ships, as built on Android.
final shippedMenu = SettingsMenu.of(
  settingsAreaBuilders,
  SettingsPlatforms.android,
);

/// The Reduce motion options, in order.
const autoOption = ReduceMotionSelectorRow.autoLabel;
const onOption = ReduceMotionSelectorRow.onLabel;
const offOption = ReduceMotionSelectorRow.offLabel;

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

/// [matching] inside the Reduce motion row, apart from the area's other rows.
Finder inReduceMotionRow(Finder matching) => find.descendant(
  of: find.byType(ReduceMotionSelectorRow),
  matching: matching,
);

/// The Reduce motion option labelled [label].
Finder reduceMotionOption(String label) => inReduceMotionRow(find.text(label));

/// Taps the Reduce motion option labelled [label] and settles.
Future<void> chooseReduceMotion(WidgetTester tester, String label) async {
  await tester.tap(reduceMotionOption(label));
  await tester.pumpAndSettle();
}

/// The label of the selected Reduce motion option.
String selectedOption(WidgetTester tester) {
  final selector = tester.widget<ChoiceSelector>(
    inReduceMotionRow(find.byType(ChoiceSelector)),
  );
  return selector.labels[selector.selectedIndex];
}

/// Where the Reduce motion selector's pill is drawn.
Rect pillRect(WidgetTester tester) => tester.getRect(
  inReduceMotionRow(
    find.descendant(
      of: find.byType(SlidingPill),
      matching: find.byType(DecoratedBox),
    ),
  ),
);

/// The cell of the Reduce motion option labelled [label].
Rect optionRect(WidgetTester tester, String label) => tester.getRect(
  find.ancestor(
    of: reduceMotionOption(label),
    matching: find.byType(ChoiceSelectorOption),
  ),
);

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
            child: const ReduceMotionSelectorRow(),
          ),
        ),
      ),
    ),
  );
}
