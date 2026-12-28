import 'package:flutter_test/flutter_test.dart';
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
Future<void> openAboutFromSettings(WidgetTester tester) async {
  await tester.tap(find.text(SettingsScreen.heading).first);
  await tester.pumpAndSettle();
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
