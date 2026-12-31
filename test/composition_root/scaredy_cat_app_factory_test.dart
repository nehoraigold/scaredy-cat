import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../fakes/movie_payloads.dart';
import 'startup_harness.dart';

const _bundledTitles = ['The Haunting', 'Quiet Film'];
const _backendUrl = 'https://example.test/';

void _expectBundledList() {
  for (final title in _bundledTitles) {
    expect(find.text(title), findsOneWidget, reason: title);
  }
}

void main() {
  testWidgets('AC-1: with no backend, the app starts and shows the bundled '
      'list', (tester) async {
    final app = StartupHarness(bundledMovies: MoviePayloads.twoMovies);

    await app.start(tester);

    expect(tester.takeException(), isNull);
    _expectBundledList();
    expect(app.requests, isEmpty);
  });

  final platforms = {
    'android': (platform: TargetPlatform.android, isWeb: false),
    'iOS': (platform: TargetPlatform.iOS, isWeb: false),
    'web': (platform: TargetPlatform.android, isWeb: true),
  };
  for (final MapEntry(key: name, value: target) in platforms.entries) {
    testWidgets('AC-2: the app starts on $name', (tester) async {
      final app = StartupHarness(
        platform: target.platform,
        isWeb: target.isWeb,
        bundledMovies: MoviePayloads.twoMovies,
      );

      await app.start(tester);

      expect(tester.takeException(), isNull);
      _expectBundledList();
    });
  }

  testWidgets('AC-3: a backend URL makes the app list the backend movies', (
    tester,
  ) async {
    final app = StartupHarness(
      isWeb: true,
      backendUrl: _backendUrl,
      bundledMovies: MoviePayloads.twoMovies,
      backend: (_) async =>
          http.Response.bytes(oneMovieTitled('From the backend'), 200),
    );

    await app.start(tester);

    expect(find.text('From the backend'), findsOneWidget);
    expect(find.text(_bundledTitles.first), findsNothing);
    expect(app.requests, isNotEmpty);
    expect(app.requests.map((request) => request.url.host), {'example.test'});
  });

  testWidgets('AC-8: a bundle that fails to load shows the error state with '
      'retry', (tester) async {
    final app = StartupHarness();

    await app.start(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(MovieLoadErrorView), findsOneWidget);
    expect(find.text(MovieLoadErrorView.retryLabel), findsOneWidget);
  });

  final failures = {
    'a server error': (http.Request _) async => http.Response('', 500),
    'an unreachable server': (http.Request _) async =>
        throw http.ClientException('offline'),
  };
  for (final MapEntry(key: name, value: backend) in failures.entries) {
    testWidgets('AC-9: with $name and nothing saved, the error state shows', (
      tester,
    ) async {
      final app = StartupHarness(
        isWeb: true,
        backendUrl: _backendUrl,
        bundledMovies: MoviePayloads.twoMovies,
        backend: backend,
      );

      await app.start(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(MovieLoadErrorView), findsOneWidget);
      expect(find.text(_bundledTitles.first), findsNothing);
    });
  }

  testWidgets('AC-11: an empty bundled list shows the empty state', (
    tester,
  ) async {
    final app = StartupHarness(bundledMovies: MoviePayloads.emptyList);

    await app.start(tester);

    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
  });
}
