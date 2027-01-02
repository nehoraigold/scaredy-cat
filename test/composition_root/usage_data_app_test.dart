import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/settings/usage_data_preference.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/settings/usage_data_row.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/movie_payloads.dart';
import '../ui/components/skip_button_finders.dart';
import '../ui/screens/end_movie_harness.dart' show backToMovies;
import '../ui/screens/settings_screen_harness.dart';
import '../ui/settings/general_harness.dart';
import '../ui/timer_harness.dart';
import '../ui/watch_movie.dart';
import 'crash_reports_app.dart';
import 'startup_harness.dart';

const _usageOn = {UsageDataPreference.key: true};

/// The only keys a usage report may have.
const _keys = {
  'kind',
  'name',
  'frames',
  'platform',
  'version',
  'build',
  'commit',
};

CrashReportsApp _app() => CrashReportsApp(savedPreferences: _usageOn)
  ..harness.buildName = '1.2.3'
  ..harness.buildNumber = '7'
  ..harness.commit = 'abc1234';

Future<void> _startMovie(WidgetTester tester) async {
  await tester.tap(find.text(scaryMovie));
  await tester.pumpAndSettle();
  await watchMovie(tester);
}

/// Starts [scaryMovie], skips, pauses, resumes and runs it to its end, then
/// turns Spoiler-free off.
Future<void> _useEverything(WidgetTester tester, StartupHarness harness) async {
  await _startMovie(tester);
  await skipBy(tester, 5);
  await tapPlaybackControl(tester);
  await tapPlaybackControl(tester);
  harness.clock.tickAt(const Duration(hours: 1, minutes: 30));
  await tester.pumpAndSettle();
  await tester.tap(backToMovies);
  await tester.pumpAndSettle();
  await tapBarTab(tester, SettingsScreen.heading);
  await openArea(tester, GeneralArea.title);
  await tapSpoilerFree(tester);
}

Future<String?> _savedEvents() =>
    SharedPreferencesAsync().getString(PreferenceReportStore.usageKey);

void main() {
  testWidgets('#536 AC-33: starting, skipping, pausing, finishing and a '
      'changed setting all reach the backend', (tester) async {
    final app = _app();
    await app.start(tester);

    await _useEverything(tester, app.harness);

    expect(
      [for (final report in app.sentReports) (report['kind'], report['name'])],
      [
        ('timer', 'started'),
        ('timer', 'adjusted'),
        ('timer', 'paused'),
        ('timer', 'finished'),
        ('setting', 'spoiler_free'),
      ],
    );
    expect(await _savedEvents(), isNull);
  });

  testWidgets('#536 AC-34: a usage report holds only the planned fields, and '
      'nothing about the movie or the value', (tester) async {
    final app = _app();
    await app.start(tester);

    await _useEverything(tester, app.harness);

    for (final report in app.sentReports) {
      expect(report.keys.toSet(), _keys);
      expect(report['kind'], anyOf('timer', 'setting'));
      expect(report['frames'], isEmpty);
      expect(report['platform'], 'web');
      expect(report['version'], '1.2.3');
      expect(report['build'], 7);
      expect(report['commit'], 'abc1234');
    }
    for (final request in app.reportRequests) {
      expect(request.url.toString(), '${backendUrl}v1/diagnostics');
      expect(
        request.body,
        isNot(matches(RegExp('Haunting|tmdb|First|Second|:30|true|false'))),
      );
    }
  });

  testWidgets('#536 AC-18: with no backend there is no row, and nothing is '
      'recorded or sent even with Usage data saved on', (tester) async {
    final harness = StartupHarness(
      isWeb: true,
      bundledMovies: MoviePayloads.twoMovies,
      savedPreferences: _usageOn,
    );
    await harness.start(tester);

    await _useEverything(tester, harness);

    expect(find.byType(UsageDataRow), findsNothing);
    expect(find.text(GeneralArea.diagnosticsTitle), findsNothing);
    expect(harness.requests, isEmpty);
    expect(await _savedEvents(), isNull);
  });

  for (final (name, answer) in [
    ('offline', CrashReportsApp.beUnreachable),
    ('failing', (http.Request _) async => http.Response('', 500)),
  ]) {
    testWidgets('#536 AC-36: with the backend $name nothing shows, ticks do '
        'not retry, and a restart sends the events', (tester) async {
      final app = _app()..answerReports = answer;
      await app.start(tester);
      await _startMovie(tester);
      await tapPlaybackControl(tester);
      expect(app.reportRequests, hasLength(1));
      for (var tick = 0; tick < 5; tick++) {
        app.harness.clock.emitTick();
      }
      await tester.pumpAndSettle();

      expect(app.reportRequests, hasLength(1));
      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(StatusCard), findsNothing);
      expect(tester.takeException(), isNull);
      expect(await app.savedQueue(), isNull, reason: 'no crash report');

      app.answerReports = CrashReportsApp.accept;
      await app.restart(tester);

      expect(app.reportRequests, hasLength(2));
      expect(app.sentReports.skip(2).map((report) => report['name']), [
        'started',
        'paused',
      ]);
      expect(await _savedEvents(), isNull);
    });
  }
}
