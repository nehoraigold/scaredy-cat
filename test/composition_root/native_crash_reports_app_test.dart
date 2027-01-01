import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/diagnostics/crash_cutoff.dart';
import 'package:scaredy_cat/data/diagnostics/android_crash_source.dart';
import 'package:scaredy_cat/data/diagnostics/http_report_sender.dart';
import 'package:scaredy_cat/domain/warnings/missed_warning.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_crash_channel.dart';
import '../fakes/fake_notification_platform.dart';
import '../fakes/movie_payloads.dart';
import '../fakes/platform_call_recorder.dart';
import '../fakes/report_builder.dart';
import '../fakes/scare_at.dart';
import '../ui/settings/crash_reports_harness.dart';
import '../ui/timer_harness.dart';
import '../ui/watch_movie.dart';
import 'crash_reports_app.dart';
import 'phone_app.dart';
import 'startup_harness.dart';

const _lead = Duration(seconds: 3);

void main() {
  testWidgets('#544 AC-1: a crash Android remembers is sent when the app is '
      'next opened', (tester) async {
    final backend = CrashReportsApp(isWeb: false);
    FakeNotificationPlatform.start(TargetPlatform.android);
    FakeCrashChannel.start().answer = [
      androidCrash(DateTime.utc(2027), signal: 11),
    ];

    final app = await watchOnPhone(tester, backend);
    await app.unmount(tester);

    expect(backend.sentReports.single, {
      'kind': 'crash',
      'name': 'signal 11',
      'frames': isEmpty,
      'platform': 'android',
    });
  });

  testWidgets('#544 AC-49: a build with no backend never asks for crashes, '
      'saves nothing about them, and a skipped warning makes no '
      'request', (tester) async {
    final app = StartupHarness(bundledMovies: MoviePayloads.twoMovies);
    final channel = FakeCrashChannel.start();
    await app.start(tester);
    await tester.tap(find.text(scaryMovie));
    await tester.pumpAndSettle();
    await watchMovie(tester);

    app.clock.tickAt(scareTimes.first + seconds(2));
    await tester.pumpAndSettle();
    expect(tester.takeException(), MissedWarning.whileInUse);
    await tapPlaybackControl(tester);

    expect(channel.calls, isEmpty);
    expect(app.requests, isEmpty);
    final savedKeys = await SharedPreferencesAsync().getKeys();
    expect(savedKeys, isNot(contains(CrashCutoff.key)));
    expect(savedKeys, isNot(contains(AndroidCrashSource.lastSeenKey)));
  });

  for (final (name, breakChannel) in [
    (
      'never answers',
      (FakeCrashChannel channel) => channel.heldAnswer = Completer<void>(),
    ),
    (
      'fails',
      (FakeCrashChannel channel) =>
          channel.failure = PlatformException(code: 'failed'),
    ),
  ]) {
    testWidgets('#544 AC-50: while the crash source $name and a request never '
        'completes, every warning fires once, on time, and nothing new '
        'shows', (tester) async {
      final backend = CrashReportsApp(isWeb: false)
        ..answerReports = (_) => Completer<http.Response>().future;
      FakeNotificationPlatform.start(TargetPlatform.android);
      breakChannel(FakeCrashChannel.start());
      final calls = PlatformCallRecorder.start(tester);
      final app = await watchOnPhone(tester, backend);
      await tapPlaybackControl(tester);
      await raiseError(tester, StateError('a bug'));
      expect(backend.reportRequests, hasLength(1));
      await tapPlaybackControl(tester);

      for (final (index, time) in scareTimes.indexed) {
        await tickTo(tester, app, time - _lead - seconds(1));
        expect(calls.plainVibrations, index);
        await tickTo(tester, app, time - _lead);
        await tickTo(tester, app, time);
        expect(calls.plainVibrations, index + 1);
      }

      expect(find.byType(SnackBar), findsNothing);
      expect(find.textContaining('report'), findsNothing);
      expect(find.textContaining('crash'), findsNothing);
      await tester.pump(HttpReportSender.timeout);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('#544 AC-51: a remounted app listens to a new crash source, '
      'whose crash is sent once', (tester) async {
    final settings = CrashReportsSettings.stored(null);
    await settings.app.pump(tester);
    final earlier = settings.crashes;

    await settings.app.remount(tester);
    final crash = buildCrash(notBefore: settings.app.wallClock.current);
    earlier.handOver(crash);
    settings.crashes.handOver(crash);
    await tester.pumpAndSettle();

    expect(earlier.isDisposed, isTrue);
    expect(settings.crashes.isDisposed, isFalse);
    expect(settings.sender.sentNames, [
      ['signal 11'],
    ]);
  });
}
