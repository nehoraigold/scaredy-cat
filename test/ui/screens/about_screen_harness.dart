import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/build_info.dart';
import 'package:scaredy_cat/ui/formatting/build_info_lines.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen/about_menu_card.dart';

import '../app_harness.dart';

/// The stamp the About mockup draws.
final mockupBuildInfo = BuildInfo(
  versionName: '0.0.1',
  buildNumber: 1,
  commit: 'c42f7e4',
  builtAt: DateTime.utc(2026, 12, 27, 8),
);

Finder inAbout(Finder matching) =>
    find.descendant(of: find.byType(AboutScreen), matching: matching);

final aboutHeading = inAbout(find.text(AboutScreen.heading));
final aboutBody = inAbout(find.text(AboutScreen.body));

/// The About row on Settings.
final aboutMenuRow = find.descendant(
  of: find.byType(AboutMenuCard),
  matching: find.text(AboutMenuCard.title),
);

Finder aboutBuildInfo(BuildInfo info) =>
    inAbout(find.text(BuildInfoLines.of(info)));

/// From the app shell, opens the Settings tab, then About from its row.
/// Settings scrolls to its end first: at large text the bottom bars cover
/// the row, and the middle of the screen, until it does.
Future<void> openAboutFromSettings(WidgetTester tester) async {
  await tester.tap(find.text(SettingsScreen.heading).first);
  await tester.pumpAndSettle();
  await _scrollUntilTappable(tester, aboutMenuRow);
  await tester.tap(aboutMenuRow);
  await tester.pumpAndSettle();
}

/// Pumps the app showing [info], and opens About through Settings.
Future<AppHarness> openAbout(
  WidgetTester tester, {
  BuildInfo info = BuildInfo.unknown,
}) async {
  final app = AppHarness(const [])..buildInfo = info;
  await app.pump(tester);
  await openAboutFromSettings(tester);
  return app;
}

/// Drags Settings up in small steps from near its top, which no bar covers,
/// until [target] can be tapped.
Future<void> _scrollUntilTappable(WidgetTester tester, Finder target) async {
  final start = tester.getTopLeft(find.byType(SettingsScreen)) + _dragStart;
  for (var step = 0; step < 20; step++) {
    if (target.hitTestable().evaluate().isNotEmpty) return;
    await tester.dragFrom(start, const Offset(0, -_dragStep));
    await tester.pumpAndSettle();
  }
}

const _dragStart = Offset(60, 60);
const _dragStep = 40.0;
