import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/data/diagnostics/preference_report_store.dart';
import 'package:scaredy_cat/data/playback/preference_saved_session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/movie_payloads.dart';
import 'startup_harness.dart';

const backendUrl = 'https://example.test/';

/// The title of the first movie of [MoviePayloads.twoMovies], and when its
/// two scares are.
const scaryMovie = 'The Haunting';
const scareTimes = [Duration(minutes: 10), Duration(hours: 1, seconds: 330)];

/// A report as it was sent.
typedef SentReport = Map<String, Object?>;

/// The app main() runs, built with a backend that lists two movies and
/// answers each report with [answerReports].
class CrashReportsApp {
  // On the web unless told otherwise: on a phone the movie list is saved in a
  // real file, which a widget test can't wait for.
  CrashReportsApp({
    Map<String, Object> savedPreferences = const {},
    bool isWeb = true,
  }) {
    harness = StartupHarness(
      isWeb: isWeb,
      backendUrl: backendUrl,
      savedPreferences: savedPreferences,
      backend: (request) async => request.method == 'POST'
          ? answerReports(request)
          : http.Response.bytes(MoviePayloads.twoMovies, 200),
    );
  }

  late final StartupHarness harness;

  Future<http.Response> Function(http.Request request) answerReports = accept;

  static Future<http.Response> accept(http.Request _) async =>
      http.Response('', 202);

  static Future<http.Response> beUnreachable(http.Request _) async =>
      throw http.ClientException('offline');

  /// Every request with reports, oldest first.
  List<http.Request> get reportRequests => [
    for (final request in harness.requests)
      if (request is http.Request && request.method == 'POST') request,
  ];

  /// Every report in those requests.
  List<SentReport> get sentReports => [
    for (final request in reportRequests)
      for (final report in _reportsIn(request.body)) report as SentReport,
  ];

  static List<Object?> _reportsIn(String body) =>
      (jsonDecode(body) as Map<String, Object?>)['reports']! as List<Object?>;

  Future<void> start(WidgetTester tester) => harness.start(tester);

  /// Closes the app and starts it again over what it saved.
  Future<void> restart(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await start(tester);
  }

  Future<String?> savedQueue() =>
      SharedPreferencesAsync().getString(PreferenceReportStore.key);

  Future<String?> savedSession() =>
      SharedPreferencesAsync().getString(PreferenceSavedSessionStore.key);
}

/// Reports [error] the way Flutter does, and takes it back from the test
/// framework, which would fail the test.
Future<void> raiseError(WidgetTester tester, Object error) async {
  FlutterError.reportError(
    FlutterErrorDetails(exception: error, library: 'a test'),
  );
  expect(tester.takeException(), same(error));
  await tester.pumpAndSettle();
}

/// Makes every plain vibration, the one a warning makes, fail for the rest of
/// the test. Returns a live count of the attempts.
int Function() failVibrations(WidgetTester tester) {
  var attempts = 0;
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method != 'HapticFeedback.vibrate' || call.arguments != null) {
      return null;
    }
    attempts++;
    throw PlatformException(code: 'failed');
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return () => attempts;
}
