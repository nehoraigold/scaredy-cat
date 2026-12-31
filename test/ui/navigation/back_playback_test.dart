import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../find_back_button.dart';
import '../screens/movies_screen_harness.dart';
import '../watch_movie.dart';

final _movieA = movieWithScaresAt('Movie A', [seconds(5)]);
final _movieB = movieWithScaresAt('Movie B', [seconds(8)]);

PlaybackController _playback(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<PlaybackController>();

Future<AppHarness> _watchMovieA(WidgetTester tester) async {
  final app = AppHarness([_movieA, _movieB]);
  await app.pump(tester);
  await app.openMovie(tester, _movieA.title);
  await watchMovie(tester);
  app.clock.tickAt(seconds(3));
  await tester.pump();
  return app;
}

void main() {
  final backs = <String, Future<void> Function(WidgetTester)>{
    'system Back': (tester) => tester.binding.handlePopRoute(),
    'the on-screen button': (tester) => tester.tap(screenBackButton),
  };
  for (final MapEntry(key: name, value: goBack) in backs.entries) {
    testWidgets('AC-8: $name keeps the timer running and alerting', (
      tester,
    ) async {
      final app = await _watchMovieA(tester);

      await goBack(tester);
      await tester.pumpAndSettle();
      app.clock.tickAt(seconds(6));
      await tester.pump();

      expect(find.byType(MoviesScreen), findsOneWidget);
      expect(_playback(tester).isPlaying, isTrue);
      expect(_playback(tester).elapsed, seconds(6));
      expect(app.alert.warned, [_movieA.jumpScares.single]);
    });
  }

  testWidgets('AC-9: reopening the same movie shows the running timer', (
    tester,
  ) async {
    final app = await _watchMovieA(tester);
    await app.systemBack(tester);

    await app.openMovie(tester, _movieA.title);

    expect(find.text('Elapsed 0:00:03'), findsOneWidget);
    expect(find.text('Watch Movie'), findsNothing);
    expect(_playback(tester).isPlaying, isTrue);
  });

  testWidgets('AC-9: opening a different movie keeps playback running', (
    tester,
  ) async {
    final app = await _watchMovieA(tester);
    await app.systemBack(tester);

    await app.openMovie(tester, _movieB.title);

    expect(find.text('Watch Movie'), findsOneWidget);
    expect(_playback(tester).isPlaying, isTrue);
    expect(_playback(tester).elapsed, seconds(3));
  });

  testWidgets('E-7: Back with a search typed shows the list', (tester) async {
    final app = AppHarness([_movieA, _movieB]);
    await app.pump(tester);
    await searchMovies(tester, 'movie a');

    await app.openMovie(tester, _movieA.title);
    await app.systemBack(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(MoviesScreen), findsOneWidget);
  });
}
