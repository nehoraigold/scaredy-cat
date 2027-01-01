import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch_row.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/settings_area.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/settings/settings_section.dart';

import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/sample_setting.dart';
import '../app_harness.dart';

/// A test-only switch row bound the way real setting rows are: it shows
/// [setting] and saves through [SettingsSaveStatus]. The setting is passed
/// in, because the app provides no test holder.
class SampleSettingRow extends StatelessWidget {
  const SampleSettingRow(this.setting, {super.key});

  final SampleSetting setting;

  static const title = 'Sample setting';
  static const helpText = 'Test-only help text';

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: setting,
    builder: (context, _) => SettingsSwitchRow(
      title: title,
      helpText: helpText,
      value: setting.isOn,
      onChanged: (value) => unawaited(
        context.read<SettingsSaveStatus>().save(
          () => setting.setOn(value: value),
        ),
      ),
    ),
  );
}

/// A test-only section of [rowCount] fixed rows titled `$name row N`, with
/// [name] as its heading unless [titled] is false.
SettingsSection sampleSection(
  String name, {
  int rowCount = 1,
  bool titled = true,
}) => SettingsSection(
  title: titled ? name : null,
  rows: [
    for (var i = 1; i <= rowCount; i++)
      (_) => SettingsSwitchRow(
        title: '$name row $i',
        value: i.isOdd,
        onChanged: (_) {},
      ),
  ],
);

/// A test-only area, with one sample section unless [sections] is given.
SettingsArea sampleArea(
  String title, {
  List<SettingsSection>? sections,
  String? summary,
  AppGlyph glyph = AppGlyph.settings,
}) => SettingsArea(
  title: title,
  glyph: glyph,
  sections: sections ?? [sampleSection('$title section')],
  summary: summary == null ? null : (_) => summary,
);

/// Pumps the whole app over [menu] and opens the Settings tab. [above] wraps
/// the app, for providers of test-only state holders.
Future<AppHarness> pumpSettings(
  WidgetTester tester,
  SettingsMenu menu, {
  List<Movie> movies = const [],
  InMemoryPreferenceStore? preferenceStore,
  Widget Function(Widget app)? above,
}) async {
  final app = AppHarness(movies, preferenceStore: preferenceStore)
    ..settingsMenu = menu;
  await tester.pumpWidget(above?.call(app.build()) ?? app.build());
  await tester.pump();
  await tapBarTab(tester, SettingsScreen.heading);
  return app;
}

/// Taps the tab labeled [label] in the tab bar, never a screen's own text.
Future<void> tapBarTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(GlassTabBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

/// Records a failed save on [status].
Future<void> failSave(SettingsSaveStatus status) =>
    status.save(() async => throw const PreferenceWriteFailure());

/// Taps [title]'s row on the Settings menu and waits for its screen.
Future<void> openArea(WidgetTester tester, String title) async {
  await tester.tap(find.widgetWithText(SettingsAreaRow, title));
  await tester.pumpAndSettle();
}

/// The app's one [SettingsSaveStatus].
SettingsSaveStatus saveStatusOf(WidgetTester tester) =>
    Provider.of<SettingsSaveStatus>(
      // Offstage too, so it works while an area screen covers the menu.
      tester.element(find.byType(SettingsScreen, skipOffstage: false)),
      listen: false,
    );

/// Turns on reduce-motion for this test.
void useReduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}
