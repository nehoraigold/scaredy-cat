import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/data/diagnostics/http_report_sender.dart';

import '../fakes/fake_notification_platform.dart';
import '../fakes/move_lifecycle.dart';
import '../ui/timer_harness.dart';
import '../ui/watch_movie.dart';
import 'crash_reports_app.dart';
import 'phone_app.dart';

const _lead = Duration(seconds: 3);

void main() {
  testWidgets('#543 AC-8: a failed vibration is sent as a warning failure once '
      'playback stops, and later scares still try', (tester) async {
    final backend = CrashReportsApp(isWeb: false);
    FakeNotificationPlatform.start(TargetPlatform.android);
    final attempts = failVibrations(tester);
    final app = await watchOnPhone(tester, backend);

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
    await watchOnPhone(tester, backend);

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
