import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/data/playback/preference_saved_session_store.dart';

import '../application/crash_reports_rig.dart';
import '../fakes/movie_payloads.dart';
import '../fakes/report_builder.dart';
import 'crash_reports_app.dart';
import 'startup_harness.dart';

void main() {
  testWidgets('#543 AC-1, AC-17: on a fresh install, an error is sent to the '
      'backend once, without opening Settings', (tester) async {
    final app = CrashReportsApp()..harness.buildName = '1.2.3';
    await app.start(tester);

    await raiseError(tester, StateError('a bug'));

    expect(
      app.reportRequests.single.url.toString(),
      '${backendUrl}v1/diagnostics',
    );
    expect(app.sentReports.single, {
      'kind': 'error',
      'name': 'StateError',
      'library': 'a test',
      'frames': isEmpty,
      'platform': 'web',
      'version': '1.2.3',
    });
    expect(await app.savedQueue(), isNull);
  });

  testWidgets('#543 AC-1: an error thrown while building is sent, and adds no '
      'other error', (tester) async {
    final app = CrashReportsApp();
    await app.start(tester);
    final context = tester.element(find.byType(Scaffold).first);

    showDialog<void>(
      context: context,
      builder: (_) => throw StateError('a broken screen'),
    ).ignore();
    await tester.pump();

    expect(tester.takeException(), isA<StateError>());
    await tester.pumpAndSettle();
    expect(app.sentReports.single['name'], 'StateError');
    expect(app.sentReports.single['frames'], isNotEmpty);
  });

  testWidgets('#543 AC-7: after a restart one error is handled and sent '
      'once', (tester) async {
    final app = CrashReportsApp();
    await app.start(tester);
    await app.restart(tester);

    await raiseError(tester, StateError('a bug'));

    expect(app.sentReports, hasLength(1));
  });

  testWidgets('#543 AC-11: a corrupt saved session is reported without the '
      'movie in it', (tester) async {
    const secretId = 'tmdb-secret';
    final app = CrashReportsApp(
      savedPreferences: {
        PreferenceSavedSessionStore.key: '{"movieId": "$secretId", oops',
      },
    );

    await app.start(tester);

    expect(tester.takeException(), isFormatException);
    expect(app.sentReports.single['name'], 'FormatException');
    expect(app.sentReports.single['library'], 'session storage');
    expect(app.reportRequests.single.body, isNot(contains(secretId)));
  });

  testWidgets('#543 AC-23, AC-34: what the backend never got is sent at the '
      'next start, with no new error', (tester) async {
    final app = CrashReportsApp()
      ..answerReports = CrashReportsApp.beUnreachable;
    await app.start(tester);
    await raiseError(tester, StateError('a bug'));
    expect(await app.savedQueue(), isNotNull);
    final failedRequests = app.reportRequests.length;

    app.answerReports = CrashReportsApp.accept;
    await app.restart(tester);

    expect(app.reportRequests, hasLength(failedRequests + 1));
    expect(app.sentReports.last['name'], 'StateError');
    expect(await app.savedQueue(), isNull);
  });

  testWidgets('#543 AC-42: a build with no backend leaves the error handlers '
      'alone and neither sends, saves nor deletes reports', (tester) async {
    final earlierOnError = FlutterError.onError;
    final earlierOnUncaught = PlatformDispatcher.instance.onError;
    final saved = await savedReports([buildReport()])
        .readString('unsent_crash_reports');
    final harness = StartupHarness(
      bundledMovies: MoviePayloads.twoMovies,
      savedPreferences: {
        'unsent_crash_reports': saved!,
        CrashReportsPreference.key: false,
      },
    );
    await harness.start(tester);

    expect(FlutterError.onError, same(earlierOnError));
    expect(PlatformDispatcher.instance.onError, same(earlierOnUncaught));
    await raiseError(tester, StateError('a bug'));

    expect(harness.requests, isEmpty);
    expect(await CrashReportsApp().savedQueue(), saved);
  });
}
