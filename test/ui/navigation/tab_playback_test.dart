import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';

final _movie = movieWithScaresAt('Movie A', [seconds(60)]);
final _other = movieWithScaresAt('Movie B', [seconds(90)]);

PlaybackController _playback(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<PlaybackController>();

Future<void> _tapAndSettle(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// Starts [_movie] and lets it run to [time] on the Movie screen.
Future<AppHarness> _watchUntil(WidgetTester tester, Duration time) async {
  final app = AppHarness([_movie, _other]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  await watchMovie(tester);
  app.clock.tickAt(time);
  await tester.pump();
  return app;
}

Future<void> _backToSettings(WidgetTester tester, AppHarness app) async {
  await app.systemBack(tester);
  await _tapAndSettle(tester, 'Settings');
}

Future<void> _tick(WidgetTester tester, AppHarness app, Duration time) async {
  app.clock.tickAt(time);
  await tester.pump();
}

void main() {
  testWidgets('AC-1: the timer keeps running through Back and Settings', (
    tester,
  ) async {
    final app = await _watchUntil(tester, seconds(30));

    await _backToSettings(tester, app);
    await _tick(tester, app, seconds(45));
    await _tapAndSettle(tester, 'Movies');
    await app.openMovie(tester, _movie.title);

    expect(find.text('Elapsed 0:00:45'), findsOneWidget);
    expect(_playback(tester).isPlaying, isTrue);
  });

  testWidgets('AC-2: a scare reached while Settings shows alerts once', (
    tester,
  ) async {
    final app = await _watchUntil(tester, seconds(30));
    await _backToSettings(tester, app);

    await _tick(tester, app, seconds(60));
    await _tick(tester, app, seconds(61));

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(app.alert.warned, [_movie.jumpScares.single]);
  });

  testWidgets('AC-4b: a paused movie stays paused through tabs and resumes', (
    tester,
  ) async {
    final app = await _watchUntil(tester, seconds(30));
    await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
    await tester.pump();

    await _backToSettings(tester, app);
    await _tick(tester, app, seconds(50));
    await _tapAndSettle(tester, 'Movies');
    await app.openMovie(tester, _movie.title);
    expect(find.text('Elapsed 0:00:30'), findsOneWidget);
    expect(_playback(tester).isPlaying, isFalse);

    await tester.tap(find.byTooltip(PlaybackControl.playLabel));
    await _tick(tester, app, seconds(31));
    expect(find.text('Elapsed 0:00:31'), findsOneWidget);
  });

  testWidgets('AC-12: rapid Back, tab switches and reopen keep playback', (
    tester,
  ) async {
    final app = await _watchUntil(tester, seconds(59));

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await _tick(tester, app, seconds(60));
    // Until Back's transition ends the shell is shifted left, which puts the
    // first tab off screen.
    await tester.pumpAndSettle();
    await tester.tap(find.text('Movies'));
    await tester.pumpAndSettle();
    await app.openMovie(tester, _movie.title);
    await _tick(tester, app, seconds(61));

    expect(tester.takeException(), isNull);
    expect(_playback(tester).elapsed, seconds(61));
    expect(app.alert.warned, [_movie.jumpScares.single]);
  });

  testWidgets('AC-13: opening a different movie after tabs keeps playback', (
    tester,
  ) async {
    final app = await _watchUntil(tester, seconds(30));
    await _backToSettings(tester, app);
    await _tapAndSettle(tester, 'Movies');

    await app.openMovie(tester, _other.title);

    expect(find.text('Watch Movie'), findsOneWidget);
    expect(_playback(tester).isPlaying, isTrue);
    expect(_playback(tester).elapsed, seconds(30));
  });
}
