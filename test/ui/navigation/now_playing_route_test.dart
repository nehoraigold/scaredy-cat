import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/session_start.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/scare_at.dart';
import '../record_platform_messages.dart';
import 'now_playing_harness.dart';

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator));

void main() {
  testWidgets('AC-7: tapping the bar opens the running timer untouched', (
    tester,
  ) async {
    final app = await playThenLeave(tester);

    await tapBar(tester);

    expect(find.byType(MovieScreen), findsOneWidget);
    expect(find.text('Elapsed 0:00:05'), findsOneWidget);
    expect(playbackOf(tester).isPlaying, isTrue);
    expect(app.clock.resetCount, 1, reason: 'only the first selection');
  });

  testWidgets('AC-8: the playing movie\'s screen shows no bar', (tester) async {
    await playThenLeave(tester);

    await tapBar(tester);

    expect(nowPlayingBar, findsNothing);
  });

  testWidgets('AC-7: tapping a finished bar opens the finished screen', (
    tester,
  ) async {
    final app = await playThenLeave(tester);
    app.clock.tickAt(seconds(5000));
    await tester.pumpAndSettle();

    await tapBar(tester);

    expect(find.text(MovieTimerLayout.backToMoviesLabel), findsOneWidget);
    expect(playbackOf(tester).status, PlaybackStatus.finished);
  });

  testWidgets('AC-9: "Back to movies" ends the session after the exit', (
    tester,
  ) async {
    final app = await playThenLeave(tester);
    app.clock.tickAt(seconds(5000));
    await tester.pumpAndSettle();
    await tapBar(tester);

    await tester.tap(find.text(MovieTimerLayout.backToMoviesLabel));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(MovieScreen.watchLabel), findsNothing);
    expect(playbackOf(tester).status, PlaybackStatus.finished);

    await tester.pumpAndSettle();
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(playbackOf(tester).status, PlaybackStatus.notStarted);
    expect(nowPlayingBar, findsNothing);
  });

  testWidgets('AC-9: system Back from the finished screen keeps the bar', (
    tester,
  ) async {
    final app = await playThenLeave(tester);
    app.clock.tickAt(seconds(5000));
    await tester.pumpAndSettle();
    await tapBar(tester);

    await app.systemBack(tester);

    expect(find.text('The movie is over'), findsOneWidget);
  });

  testWidgets('E-6: a double tap on the bar pushes one route', (tester) async {
    final app = await playThenLeave(tester);

    await tester.tap(nowPlayingBar);
    await tester.tap(nowPlayingBar, warnIfMissed: false);
    await tester.pumpAndSettle();
    await app.systemBack(tester);

    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(_navigator(tester).canPop(), isFalse);
  });

  testWidgets('AC-12: a label change is announced only on the shell', (
    tester,
  ) async {
    final announced = recordAnnouncements(tester);
    final app = await playThenLeave(tester);
    expect(announced, [SessionStart.announcement]);
    announced.clear();

    app.clock.tickAt(seconds(121));
    await tester.pumpAndSettle();
    expect(announced, ['Jump scare now']);

    app.clock.tickAt(seconds(131));
    await tester.pump();
    await tapBar(tester);
    app.clock.tickAt(seconds(3995));
    await tester.pumpAndSettle();

    expect(announced, ['Jump scare now', 'Next scare in']);
  });
}
