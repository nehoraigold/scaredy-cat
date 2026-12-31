import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app.dart';
import 'package:scaredy_cat/ui/theme/app_theme.dart';

import '../fakes/sample_movies.dart';
import '../ui/app_harness.dart';
import '../ui/find_back_button.dart';
import '../ui/watch_movie.dart';

final _quiet = SampleMovies.quietFilm.title;
final _haunting = SampleMovies.haunting.title;

PlaybackController _controller(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<PlaybackController>();

/// Opens the Ready screen too, because only Watch Movie selects a movie. A
/// movie with no scares has no Watch Movie, so this opens one with scares.
Future<void> _mountAndOpen(WidgetTester tester, AppHarness app) async {
  await app.pump(tester);
  await app.openMovie(tester, _haunting);
  await openReadyScreen(tester);
}

void main() {
  testWidgets(
    'AC-2: ScaredyCatApp renders the movie list from the injected reader',
    (tester) async {
      final app = AppHarness(SampleMovies.two);

      await app.pump(tester);

      expect(app.reader.callCount, 1);
      for (final movie in SampleMovies.two) {
        expect(find.text(movie.title), findsOneWidget);
      }
    },
  );

  testWidgets('AC-21: a mount calls the clock factory once', (tester) async {
    final app = AppHarness(SampleMovies.two);
    await app.pump(tester);

    await app.openMovie(tester, _quiet);
    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();
    await app.openMovie(tester, _haunting);

    expect(app.createdClocks, hasLength(1));
    expect(_controller(tester).isPlaying, app.clock.isRunning);
    expect(app.clock.isDisposed, isFalse);
  });

  testWidgets('AC-22: a remount gets a new, open clock', (tester) async {
    final app = AppHarness(SampleMovies.two);
    await _mountAndOpen(tester, app);

    await app.unmount(tester);
    await _mountAndOpen(tester, app);

    expect(app.createdClocks, hasLength(2));
    expect(app.createdClocks.first, isNot(same(app.createdClocks.last)));
    expect(_controller(tester).start, returnsNormally);
    expect(app.clock.isRunning, isTrue);
  });

  testWidgets('AC-23: a remount disposes only the first clock', (tester) async {
    final app = AppHarness(SampleMovies.two);
    await _mountAndOpen(tester, app);

    await app.unmount(tester);
    await _mountAndOpen(tester, app);

    expect(app.createdClocks.first.isDisposed, isTrue);
    expect(app.createdClocks.last.isDisposed, isFalse);
  });

  testWidgets('AC-25: a remount reuses the reader and the alert', (
    tester,
  ) async {
    final app = AppHarness(SampleMovies.two);
    await app.pump(tester);
    final firstMount = tester.widget<ScaredyCatApp>(find.byType(ScaredyCatApp));

    await app.remount(tester);
    final secondMount = tester.widget<ScaredyCatApp>(
      find.byType(ScaredyCatApp),
    );

    expect(app.reader.callCount, 2);
    expect(
      secondMount.movieListSources.reader,
      same(firstMount.movieListSources.reader),
    );
    expect(
      secondMount.haptics.jumpScareAlert,
      same(firstMount.haptics.jumpScareAlert),
    );
    expect(find.text(SampleMovies.haunting.title), findsOneWidget);
  });

  test('AC-26: main() hands ScaredyCatApp the real clock as a factory', () {
    final source = File('lib/composition_root/startup_inputs.dart')
        .readAsStringSync();

    expect(source, contains('createPlaybackClock: TimerPlaybackClock.new'));
  });

  testWidgets('AC-1b: ScaredyCatApp passes AppTheme.build() to MaterialApp', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme, AppTheme.build());
    for (final path in [
      'lib/main.dart',
      'lib/composition_root/scaredy_cat_app_factory.dart',
    ]) {
      final source = File(path).readAsStringSync();
      expect(source, isNot(contains('ColorScheme.fromSeed')), reason: path);
      expect(source, isNot(contains('Colors.')), reason: path);
    }
  });
}
