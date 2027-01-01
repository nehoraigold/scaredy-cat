import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/settings/display_motion_area.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import '../screens/settings_screen_harness.dart';
import '../screens/warning_test_harness.dart';
import '../settings/display_motion_harness.dart' show shippedMenu;
import 'look_harness.dart';

Future<LookHarness> _menu(WidgetTester tester, AppLook look) async {
  final app = LookHarness(const [], look: look)..settingsMenu = shippedMenu;
  app.backgroundWarningPermission.access = BackgroundWarningAccess.allowed;
  await app.pump(tester);
  await tapBarTab(tester, 'Settings');
  return app;
}

ReachState _area(String title) => (tester, look) async {
  final app = await _menu(tester, look);
  await openArea(tester, title);
  return app;
};

/// An area with a switch on and a switch off, which no shipped one is sure to
/// have.
Future<LookHarness> _switches(WidgetTester tester, AppLook look) async {
  final app = LookHarness(const [], look: look)
    ..settingsMenu = SettingsMenu([
      sampleArea('Samples', sections: [sampleSection('Sample', rowCount: 2)]),
    ]);
  await app.pump(tester);
  await tapBarTab(tester, 'Settings');
  await openArea(tester, 'Samples');
  return app;
}

Future<LookHarness> _about(WidgetTester tester, AppLook look) async {
  final app = await _menu(tester, look);
  await tester.tap(find.text(AboutScreen.heading));
  await tester.pumpAndSettle();
  return app;
}

Future<LookHarness> _warningTest(WidgetTester tester, AppLook look) async {
  final app = await _area(WarningsArea.title)(tester, look);
  await tester.ensureVisible(testRow);
  await tester.pumpAndSettle();
  await openWarningTest(tester);
  return app;
}

Future<LookHarness> _waitingTest(WidgetTester tester, AppLook look) async {
  final app = await _warningTest(tester, look);
  await sendTest(tester);
  await waitSeconds(tester, app, 3);
  await tester.pumpAndSettle();
  return app;
}

final _states = <String, ReachState>{
  'the Settings menu': _menu,
  'an area with a switch on and one off': _switches,
  'Display & Motion, with its selector': _area(DisplayMotionArea.title),
  'Warnings, with its selectors': _area(WarningsArea.title),
  'About': _about,
  'the warning test\'s start and steps': _warningTest,
  'the warning test\'s countdown': _waitingTest,
};

void main() {
  _states.forEach((name, reach) {
    testWidgets('#541 AC-7, AC-9: $name follows the look in one frame', (
      tester,
    ) async {
      await expectSwitchesInOneFrame(tester, reach);
    });
  });
}
