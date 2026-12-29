import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/warning_lead_time_preference.dart';
import 'package:scaredy_cat/ui/components/choice_selector.dart';
import 'package:scaredy_cat/ui/components/settings_area_row.dart';
import 'package:scaredy_cat/ui/settings/warn_me_selector_row.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';

import '../app_harness.dart';
import '../screens/settings_screen_harness.dart';
import 'display_motion_harness.dart';

/// The "Warn me" options, in order.
const warnMeOptions = ['At scare', '3 s', '5 s', '10 s'];

/// Pumps the app with the shipped menu and, unless [storedSeconds] is null,
/// that lead already saved, then opens the Settings tab.
Future<AppHarness> pumpWarningsMenu(
  WidgetTester tester, {
  int? storedSeconds,
}) async {
  final app = AppHarness(const [])..settingsMenu = shippedMenu;
  if (storedSeconds != null) {
    await app.preferenceStore.writeInt(
      WarningLeadTimePreference.key,
      value: storedSeconds,
    );
  }
  await app.pump(tester);
  await tapBarTab(tester, 'Settings');
  return app;
}

/// [pumpWarningsMenu], then opens Warnings.
Future<AppHarness> pumpWarnings(
  WidgetTester tester, {
  int? storedSeconds,
}) async {
  final app = await pumpWarningsMenu(tester, storedSeconds: storedSeconds);
  await openArea(tester, WarningsArea.title);
  return app;
}

/// [matching] inside the Warn me row.
Finder inWarnMeRow(Finder matching) =>
    find.descendant(of: find.byType(WarnMeSelectorRow), matching: matching);

/// Taps the Warn me option labelled [label] and settles.
Future<void> chooseWarnMe(WidgetTester tester, String label) async {
  await tester.tap(inWarnMeRow(find.text(label)));
  await tester.pumpAndSettle();
}

/// The label of the selected Warn me option.
String selectedWarnMe(WidgetTester tester) {
  final selector = tester.widget<ChoiceSelector>(
    inWarnMeRow(find.byType(ChoiceSelector)),
  );
  return selector.labels[selector.selectedIndex];
}

/// The Warnings menu row's summary.
String? warningsSummary(WidgetTester tester) => tester
    .widget<SettingsAreaRow>(
      find.widgetWithText(SettingsAreaRow, WarningsArea.title),
    )
    .summary;
