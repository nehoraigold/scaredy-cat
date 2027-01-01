import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/settings/spoiler_free_row.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/movie_payloads.dart';
import '../ui/screens/movies_list_spoiler_harness.dart' show movieRowTexts;
import '../ui/screens/settings_screen_harness.dart';
import '../ui/settings/general_harness.dart';
import 'startup_harness.dart';

/// The key every version saves under. Spelled out, so renaming the constant
/// fails here instead of losing viewers' choices.
const _key = 'spoiler_free';

/// The rows of [MoviePayloads.twoMovies], with their levels or their counts.
const _rowsWithLevels = [
  ['The Haunting', '1999 · Tame'],
  ['Quiet Film', '2001 · No jump scares'],
];
const _rowsWithCounts = [
  ['The Haunting', '1999 · 2 jump scares'],
  ['Quiet Film', '2001 · No jump scares'],
];

StartupHarness _app({Map<String, Object> saved = const {}}) => StartupHarness(
  bundledMovies: MoviePayloads.twoMovies,
  savedPreferences: saved,
);

Future<void> _restart(WidgetTester tester, StartupHarness app) async {
  await tester.pumpWidget(const SizedBox());
  await app.start(tester);
}

/// From the Movies tab the app starts on, checks that the list, the General
/// summary and the switch all agree that Spoiler-free is on or off. Ends on
/// General.
Future<void> _expectEverywhere(
  WidgetTester tester, {
  required bool isOn,
}) async {
  expect(movieRowTexts(tester), isOn ? _rowsWithLevels : _rowsWithCounts);
  await tapBarTab(tester, SettingsScreen.heading);
  expect(generalSummary(tester), isOn ? SpoilerFreeRow.title : null);
  await openArea(tester, GeneralArea.title);
  expect(spoilerFreeValue(tester), isOn);
}

void main() {
  testWidgets('#523 AC-6: a fresh install starts with Spoiler-free on and '
      'saves no choice', (tester) async {
    await _app().start(tester);

    await _expectEverywhere(tester, isOn: true);

    expect(await SharedPreferencesAsync().containsKey(_key), isFalse);
  });

  for (final (id, saved) in [('AC-8', false), ('AC-9', true)]) {
    testWidgets('#523 $id: ${saved ? 'on' : 'off'} saved by an earlier version '
        'still applies after updating and restarting', (tester) async {
      final app = _app(saved: {_key: saved});

      await app.start(tester);
      await _expectEverywhere(tester, isOn: saved);
      await _restart(tester, app);
      await _expectEverywhere(tester, isOn: saved);

      expect(await SharedPreferencesAsync().getBool(_key), saved);
    });
  }

  testWidgets('#523 AC-10: each choice made on a fresh install survives a '
      'restart', (tester) async {
    final app = _app();
    await app.start(tester);
    await _expectEverywhere(tester, isOn: true);

    for (final chosen in [false, true]) {
      await tapSpoilerFree(tester);
      await _restart(tester, app);

      await _expectEverywhere(tester, isOn: chosen);
    }
  });
}
