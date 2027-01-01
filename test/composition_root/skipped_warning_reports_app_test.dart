import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/data/diagnostics/error_report_builder.dart';
import 'package:scaredy_cat/data/diagnostics/flutter_error_source.dart';
import 'package:scaredy_cat/data/warnings/reported_missed_warnings.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_plan.dart';
import 'package:scaredy_cat/domain/warnings/missed_warning.dart';

import '../application/crash_reports_rig.dart';
import '../fakes/fake_notification_platform.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/platform_call_recorder.dart';
import '../fakes/report_capture.dart';
import '../fakes/scare_at.dart';
import '../ui/timer_harness.dart';
import 'crash_reports_app.dart';
import 'phone_app.dart';

const _tooLate = Duration(seconds: 2);

/// Starts an Android phone's notifications, allowed or not.
FakeNotificationPlatform _notifications({required bool isAllowed}) =>
    FakeNotificationPlatform.start(TargetPlatform.android)
      ..grantAll(granted: isAllowed);

Matcher _skipReport({required String action}) => equals({
  'kind': 'warningFailure',
  'name': 'MissedWarning',
  'library': 'jump scare warnings',
  'action': action,
  'frames': isEmpty,
  'platform': 'android',
});

void main() {
  for (final (name, runtime) in [
    ('a scare', null),
    ("a scare and the movie's end", scareTimes.first + seconds(1)),
  ]) {
    testWidgets('#544 AC-38: a clock that jumps past $name while the app is in '
        'use is sent once playback stops, with no vibration', (tester) async {
      final backend = CrashReportsApp(isWeb: false);
      _notifications(isAllowed: true);
      final calls = PlatformCallRecorder.start(tester);
      final app = await watchOnPhone(
        tester,
        backend,
        movie: movieWithScaresAt(scaryMovie, [
          scareTimes.first,
        ], runtime: runtime),
      );

      await tickTo(tester, app, scareTimes.first + _tooLate);
      expect(tester.takeException(), MissedWarning.whileInUse);
      expect(calls.plainVibrations, 0);
      if (app.clock.isRunning) {
        expect(backend.reportRequests, isEmpty);
        await tapPlaybackControl(tester);
      }

      expect(
        backend.sentReports.single,
        _skipReport(action: 'warning while the app was in use'),
      );
    });
  }

  testWidgets('#544 AC-39: a scare that no notification took, when others '
      'were, is sent after coming back', (tester) async {
    final backend = CrashReportsApp(isWeb: false);
    _notifications(isAllowed: true);
    // One more than the phone keeps pending.
    final times = [
      for (
        var scare = 1;
        scare <= BackgroundWarningPlan.maxPending + 1;
        scare++
      )
        Duration(minutes: scare),
    ];
    final app = await watchOnPhone(
      tester,
      backend,
      movie: movieWithScaresAt(scaryMovie, times),
    );

    await suspendFor(tester, app, times.last + _tooLate);
    expect(tester.takeException(), MissedWarning.whileAway);
    await tapPlaybackControl(tester);

    expect(
      backend.sentReports.single,
      _skipReport(action: 'warning while the app was not in use'),
    );
  });

  testWidgets('#544 AC-40: without the notification permission, a scare that '
      'passes while away is not sent', (tester) async {
    final backend = CrashReportsApp(isWeb: false);
    _notifications(isAllowed: false);
    final app = await watchOnPhone(tester, backend);

    await suspendFor(tester, app, scareTimes.first + _tooLate);
    await tapPlaybackControl(tester);

    expect(backend.sentReports, isEmpty);
  });

  testWidgets('#544 AC-40: when notifications fail, only that failure is '
      'sent', (tester) async {
    final backend = CrashReportsApp(isWeb: false);
    _notifications(isAllowed: true).failing.add('zonedSchedule');
    final app = await watchOnPhone(tester, backend);

    await suspendFor(tester, app, scareTimes.first + _tooLate);
    expect(tester.takeException(), isA<PlatformException>());
    await tapPlaybackControl(tester);

    expect(backend.sentReports.single['library'], 'background warnings');
  });

  testWidgets('#544 AC-41: a scare that a notification took is not '
      'sent', (tester) async {
    final backend = CrashReportsApp(isWeb: false);
    final notifications = _notifications(isAllowed: true);
    final app = await watchOnPhone(tester, backend);

    await suspendFor(tester, app, scareTimes.first + _tooLate);
    await tapPlaybackControl(tester);

    expect(notifications.methods, contains('zonedSchedule'));
    expect(backend.sentReports, isEmpty);
  });

  testWidgets('#544 AC-45: on the web the same jump reports '
      'nothing', (tester) async {
    final app = CrashReportsApp();
    await app.start(tester);
    await tester.tap(find.text(scaryMovie));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Watch Movie'));
    await tester.pumpAndSettle();

    app.harness.clock.tickAt(scareTimes.first + _tooLate);
    await tester.pumpAndSettle();
    await tapPlaybackControl(tester);

    expect(tester.takeException(), isNull);
    expect(app.sentReports, isEmpty);
  });

  testWidgets('#544 AC-45: on desktop the same jump reports '
      'nothing', (tester) async {
    final backend = CrashReportsApp(
      isWeb: false,
      platform: TargetPlatform.macOS,
    );
    final app = await watchOnPhone(tester, backend);

    await tickTo(tester, app, scareTimes.first + _tooLate);
    await tapPlaybackControl(tester);

    expect(tester.takeException(), isNull);
    expect(backend.sentReports, isEmpty);
  });

  test('#544 AC-46: many skips in one run send one report for each of the two '
      'cases', () async {
    captureReports();
    final rig = await CrashReportsRig.started();
    final errors = FlutterErrorSource(
      const ErrorReportBuilder(platform: 'android', build: BuildInfo.unknown),
    )..onReport = rig.source.raise;
    addTearDown(errors.dispose);

    for (var skip = 0; skip < 10; skip++) {
      MissedWarning.values.forEach(const ReportedMissedWarnings().report);
      await pumpEventQueue();
    }

    expect(
      rig.sender.requests.expand((reports) => reports).map((r) => r.action),
      unorderedEquals([
        'warning while the app was in use',
        'warning while the app was not in use',
      ]),
    );
  });

  testWidgets('#544 AC-47: while crash reports are off a skip is not kept, and '
      'turning them on sends nothing for it', (tester) async {
    final backend = CrashReportsApp(isWeb: false);
    _notifications(isAllowed: true);
    final app = await watchOnPhone(
      tester,
      backend,
      preferenceStore: InMemoryPreferenceStore({
        SpoilerFreePreference.key: false,
        CrashReportsPreference.key: false,
      }),
    );

    await tickTo(tester, app, scareTimes.first + _tooLate);
    expect(tester.takeException(), MissedWarning.whileInUse);
    await tapPlaybackControl(tester);
    expect(await backend.savedQueue(), isNull);

    await tester
        .element(find.byType(MaterialApp))
        .read<CrashReportsPreference>()
        .choose(value: true);
    await tester.pumpAndSettle();
    expect(backend.sentReports, isEmpty);
  });
}
