import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/warnings/warning_test_result_preference.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';
import 'package:scaredy_cat/ui/components/settings/settings_action_row.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_actions.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/settings/warning_test_row.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';

import '../../fakes/settings_platforms.dart';
import '../app_harness.dart';
import 'settings_screen_harness.dart';

/// The shipped Settings menu on the platform with [destination].
SettingsMenu menuFor(WarningDestination destination) =>
    SettingsMenu.of(settingsAreaBuilders, switch (destination) {
      WarningDestination.phoneOrWatch => SettingsPlatforms.iOS,
      WarningDestination.phone => SettingsPlatforms.android,
      WarningDestination.none => SettingsPlatforms.web,
    });

/// Pumps the app for [destination] with notifications at [access] and,
/// unless null, [stored] saved as the last result, then opens Warnings.
Future<AppHarness> pumpWarningsFor(
  WidgetTester tester, {
  WarningDestination destination = WarningDestination.phone,
  BackgroundWarningAccess access = BackgroundWarningAccess.allowed,
  WarningTestResult? stored,
}) async {
  final app = AppHarness(const [])
    ..settingsMenu = menuFor(destination)
    ..warningDestination = destination;
  app.backgroundWarningPermission.access = access;
  if (stored != null) {
    await app.preferenceStore.writeString(
      WarningTestResultPreference.key,
      value: stored.name,
    );
  }
  await app.pump(tester);
  await tapBarTab(tester, 'Settings');
  await openArea(tester, WarningsArea.title);
  return app;
}

/// [pumpWarningsFor], then opens the test.
Future<AppHarness> pumpWarningTest(
  WidgetTester tester, {
  WarningDestination destination = WarningDestination.phone,
  BackgroundWarningAccess access = BackgroundWarningAccess.allowed,
}) async {
  final app = await pumpWarningsFor(
    tester,
    destination: destination,
    access: access,
  );
  await openWarningTest(tester);
  return app;
}

/// The Test background warning row.
final testRow = find.widgetWithText(SettingsActionRow, WarningTestRow.title);

/// The row's second line.
String? testRowResult(WidgetTester tester) =>
    tester.widget<SettingsActionRow>(testRow).helpText;

final testScreen = find.byType(WarningTestScreen);

Future<void> openWarningTest(WidgetTester tester) async {
  await tester.tap(testRow);
  await tester.pumpAndSettle();
}

/// Taps the bottom-bar button labeled [label] and settles.
Future<void> tapAction(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(WarningTestActions),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

/// Sends the test, so it waits.
Future<void> sendTest(WidgetTester tester) =>
    tapAction(tester, WarningTestActions.sendLabel);

/// Hides the app until the test is due, then brings it back, so it asks.
Future<void> returnWhenDue(WidgetTester tester, AppHarness app) async {
  app.visibility.hide();
  app.wallClock.advance(const Duration(seconds: 12));
  app.visibility.show();
  await tester.pumpAndSettle();
}

/// Sends, then returns when due, so the test asks.
Future<void> reachQuestion(WidgetTester tester, AppHarness app) async {
  await sendTest(tester);
  await returnWhenDue(tester, app);
}

/// Lets [seconds] pass on the wall clock and the test's ticker.
Future<void> waitSeconds(WidgetTester tester, AppHarness app, int seconds) =>
    _repeat(seconds, () async {
      app.wallClock.advance(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    });

Future<void> _repeat(int times, Future<void> Function() step) async {
  for (var i = 0; i < times; i++) {
    await step();
  }
}

/// The labels of the buttons in the bottom bar, top to bottom.
List<String> actionLabels(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(
      of: find.byType(WarningTestActions),
      matching: find.byType(Text),
    ),
  ))
    text.data!,
];
