import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app_factory.dart';
import 'package:scaredy_cat/data/diagnostics/http_report_sender.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';

import '../fakes/fake_notification_platform.dart';
import '../fakes/move_lifecycle.dart';
import '../fakes/scare_at.dart';
import '../fakes/use_shared_preferences_platform.dart';
import '../ui/app_harness.dart';
import '../ui/timer_harness.dart';
import '../ui/watch_movie.dart';
import 'crash_reports_app.dart';

const _lead = Duration(seconds: 3);

/// A phone that plays a movie with the shipped app's vibration, notifications
/// and crash reports, which go to [backend].
Future<AppHarness> _watchOnPhone(
  WidgetTester tester,
  CrashReportsApp backend,
) async {
  useSharedPreferencesPlatform(InMemorySharedPreferencesAsync.empty());
  moveLifecycleTo(tester, AppLifecycleState.resumed);
  final app = AppHarness([movieWithScaresAt(scaryMovie, scareTimes)])
    ..usesRealLifecycle = true
    ..shipped = ScaredyCatAppFactory.create(backend.harness.inputs);
  // The shipped notifications skip a warning that is already past.
  app.wallClock.current = DateTime.now();
  await app.pump(tester);
  await app.openMovie(tester, scaryMovie);
  await watchMovie(tester);
  return app;
}

void main() {
  testWidgets('#543 AC-8: a failed vibration is sent as a warning failure once '
      'playback stops, and later scares still try', (tester) async {
    final backend = CrashReportsApp(isWeb: false);
    FakeNotificationPlatform.start(TargetPlatform.android);
    final attempts = failVibrations(tester);
    final app = await _watchOnPhone(tester, backend);

    for (final (index, time) in scareTimes.indexed) {
      await tickTo(tester, app, time);
      expect(attempts(), index + 1);
      expect(tester.takeException(), isA<PlatformException>());
    }
    expect(backend.reportRequests, isEmpty);

    await tapPlaybackControl(tester);

    final report = backend.sentReports.single;
    expect(report['kind'], 'warningFailure');
    expect(report['library'], 'haptics');
    expect(report['action'], 'vibrating');
    expect(report['platform'], 'android');
  });

  testWidgets('#543 AC-9: background warnings that fail to schedule are sent '
      'as a warning failure once the app is back and not playing', (
    tester,
  ) async {
    final backend = CrashReportsApp(isWeb: false);
    FakeNotificationPlatform.start(TargetPlatform.android)
      ..grantAll(granted: true)
      ..failing.add('zonedSchedule');
    await _watchOnPhone(tester, backend);

    moveLifecycleTo(tester, AppLifecycleState.paused);
    await tester.pump();
    expect(tester.takeException(), isA<PlatformException>());
    moveLifecycleTo(tester, AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(backend.reportRequests, isEmpty, reason: 'the movie still plays');

    await tapPlaybackControl(tester);

    final report = backend.sentReports.single;
    expect(report['kind'], 'warningFailure');
    expect(report['library'], 'background warnings');
  });

  testWidgets('#543 AC-41: while a request never completes, every warning is '
      'on time and nothing about reports shows', (tester) async {
    final app = CrashReportsApp()
      ..answerReports = (_) => Completer<http.Response>().future;
    final vibrations = failVibrations(tester);
    await app.start(tester);
    await raiseError(tester, StateError('a bug'));
    expect(app.reportRequests, hasLength(1));
    await tester.tap(find.text(scaryMovie));
    await tester.pumpAndSettle();
    await watchMovie(tester);

    for (final (index, time) in scareTimes.indexed) {
      app.harness.clock.tickAt(time - _lead - const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(vibrations(), index);
      app.harness.clock.tickAt(time - _lead);
      await tester.pumpAndSettle();
      expect(vibrations(), index + 1);
      tester.takeException();
    }

    expect(find.byType(SnackBar), findsNothing);
    expect(find.textContaining('report'), findsNothing);
    await tester.pump(HttpReportSender.timeout);
    expect(tester.takeException(), isNull);
  });
}
