import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen/about_menu_card.dart';

import '../fakes/movie_payloads.dart';
import '../ui/screens/about_screen_harness.dart';
import 'startup_harness.dart';

Finder _settingsRow(String summary) => find.descendant(
  of: find.byType(AboutMenuCard),
  matching: find.text(summary),
);

/// The first line of About's build info.
Finder _aboutVersion(String line) =>
    inAbout(find.textContaining(RegExp('^${RegExp.escape(line)}\n')));

/// Starts the app with the Flutter tool's version values set to [name] and
/// [number], and opens Settings.
Future<void> _startOnSettings(
  WidgetTester tester,
  String? name,
  String? number,
) async {
  final app = StartupHarness(bundledMovies: MoviePayloads.twoMovies)
    ..buildName = name
    ..buildNumber = number;
  await app.start(tester);
  await tester.tap(find.text(SettingsScreen.heading).first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('#367 AC-10: Settings shows the version without the number', (
    tester,
  ) async {
    await _startOnSettings(tester, '0.0.1', '1');

    expect(_settingsRow('Version 0.0.1'), findsOneWidget);
  });

  testWidgets('#367 AC-11: About shows the version and the number', (
    tester,
  ) async {
    await _startOnSettings(tester, '0.0.1', '1');
    await openAboutFromSettings(tester);

    expect(_aboutVersion('Version 0.0.1 (1)'), findsOneWidget);
  });

  testWidgets('#367 AC-12: with no version, both say unknown', (tester) async {
    await _startOnSettings(tester, null, null);
    expect(tester.takeException(), isNull);
    expect(_settingsRow('Version unknown'), findsOneWidget);

    await openAboutFromSettings(tester);
    expect(_aboutVersion('Version unknown'), findsOneWidget);
  });

  testWidgets('#367 AC-13: an invalid number shows only the name', (
    tester,
  ) async {
    await _startOnSettings(tester, '1.0.0', 'x');
    expect(_settingsRow('Version 1.0.0'), findsOneWidget);

    await openAboutFromSettings(tester);
    expect(_aboutVersion('Version 1.0.0'), findsOneWidget);
    expect(inAbout(find.textContaining('null')), findsNothing);
  });

  testWidgets('#367 AC-14: other values show as they are', (tester) async {
    await _startOnSettings(tester, '2.0.0', '9');
    expect(_settingsRow('Version 2.0.0'), findsOneWidget);

    await openAboutFromSettings(tester);
    expect(_aboutVersion('Version 2.0.0 (9)'), findsOneWidget);
  });
}
