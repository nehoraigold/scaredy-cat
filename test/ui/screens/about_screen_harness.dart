import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/build_info.dart';
import 'package:scaredy_cat/ui/formatting/build_info_lines.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';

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

Finder aboutBuildInfo(BuildInfo info) =>
    inAbout(find.text(BuildInfoLines.of(info)));

/// Pumps the app showing [info], and opens the About tab.
Future<AppHarness> openAbout(
  WidgetTester tester, {
  BuildInfo info = BuildInfo.unknown,
}) async {
  final app = AppHarness(const [])..buildInfo = info;
  await app.pump(tester);
  await tester.tap(find.text(AboutScreen.heading));
  await tester.pumpAndSettle();
  return app;
}
