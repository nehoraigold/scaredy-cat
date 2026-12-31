import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/display_motion_area.dart';
import 'package:scaredy_cat/ui/settings/keep_screen_on_row.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../screens/settings_screen_harness.dart';
import '../watch_movie.dart';
import 'display_motion_harness.dart';

final playingMovie = movieWithScaresAt('The Haunting', [seconds(30)]);

/// [matching] inside the Keep screen on row.
Finder inKeepScreenOnRow(Finder matching) =>
    find.descendant(of: find.byType(KeepScreenOnRow), matching: matching);

/// The Keep screen on switch's value.
bool keepScreenOnValue(WidgetTester tester) => tester
    .widget<SettingsSwitch>(inKeepScreenOnRow(find.byType(SettingsSwitch)))
    .value;

/// Scrolls the Keep screen on row into view, taps it and settles.
Future<void> tapKeepScreenOn(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(KeepScreenOnRow));
  await tester.pumpAndSettle();
  await tester.tap(find.text(KeepScreenOnRow.title));
  await tester.pumpAndSettle();
}

/// Starts [playingMovie], then opens Display & Motion over it.
Future<AppHarness> openDisplayMotionWhilePlaying(WidgetTester tester) async {
  final app = AppHarness([playingMovie])..settingsMenu = shippedMenu;
  await app.pump(tester);
  await app.openMovie(tester, playingMovie.title);
  await watchMovie(tester);
  await app.systemBack(tester);
  await tapBarTab(tester, SettingsScreen.heading);
  await openArea(tester, DisplayMotionArea.title);
  return app;
}
