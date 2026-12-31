import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_summary.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/scare_at.dart';
import 'now_playing_harness.dart';
import 'switch_movie_harness.dart';

final _twelveMinutes = seconds(720);

void main() {
  testWidgets('AC-3: opening B keeps A playing, in sync and selected', (
    tester,
  ) async {
    final app = await browseOtherWhilePlaying(tester, elapsed: _twelveMinutes);
    expect(playbackOf(tester).status, PlaybackStatus.playing);
    expect(selectionOf(tester).value, same(nowPlayingMovie));

    app.clock.tickAt(seconds(750));
    await tester.pump();

    expect(shownMovie(tester), same(otherMovie));
    expect(playbackOf(tester).elapsed, seconds(750));
    expect(playbackOf(tester).status, PlaybackStatus.playing);
  });

  testWidgets('AC-4: opening B leaves a paused A paused, not reset', (
    tester,
  ) async {
    final app = await browseOtherWhilePlaying(
      tester,
      elapsed: _twelveMinutes,
      paused: true,
    );
    app.clock.tickAt(seconds(750));
    await tester.pump();

    expect(playbackOf(tester).status, PlaybackStatus.paused);
    expect(playbackOf(tester).elapsed, _twelveMinutes);
    // Only the reset from selecting A on Watch Movie.
    expect(app.clock.resetCount, 1);
  });

  testWidgets('AC-5: a scare of A due on B fires once', (tester) async {
    final app = await browseOtherWhilePlaying(tester, elapsed: seconds(120));

    app.clock.tickAt(seconds(131));
    await tester.pump();
    await app.systemBack(tester);
    app.clock.tickAt(seconds(132));
    await tester.pump();

    expect(app.alert.warned, [nowPlayingMovie.jumpScares.first]);
  });

  testWidgets('AC-6: B shows its idle screen with A in the bar', (
    tester,
  ) async {
    await browseOtherWhilePlaying(tester);

    expect(find.byType(ScareSummary), findsOneWidget);
    expect(find.text(MovieScreen.watchHint), findsOneWidget);
    expect(find.byType(JumpScareTile), findsOneWidget);
    final watch = find.widgetWithText(FilledButton, MovieScreen.watchLabel);
    expect(tester.widget<FilledButton>(watch).onPressed, isNotNull);
    expect(nowPlayingBar, findsOneWidget);
    expect(
      find.descendant(of: nowPlayingBar, matching: find.text('Movie A')),
      findsOneWidget,
    );
    expect(find.text('02:05'), findsOneWidget);
  });

  for (final paused in [false, true]) {
    final state = paused ? 'paused' : 'playing';
    testWidgets('AC-12: after Back from B, $state A shows its timer in sync', (
      tester,
    ) async {
      final app = await browseOtherWhilePlaying(tester, paused: paused);

      await app.systemBack(tester);
      app.clock.tickAt(seconds(9));
      await app.openMovie(tester, nowPlayingMovie.title);

      expect(find.byType(MovieTimerLayout), findsOneWidget);
      expect(
        find.text(paused ? 'Elapsed 0:00:05' : 'Elapsed 0:00:09'),
        findsOneWidget,
      );
    });
  }

  testWidgets('AC-13: a bar tap on B replaces B with A', (tester) async {
    final app = await browseOtherWhilePlaying(tester);
    app.clock.tickAt(seconds(7));

    await tapBar(tester);
    expect(shownMovie(tester), same(nowPlayingMovie));
    expect(find.text('Elapsed 0:00:07'), findsOneWidget);

    await app.systemBack(tester);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(find.byType(MovieScreen), findsNothing);
  });

  testWidgets('EC-4: a finished A opened from the list shows its finished '
      'screen, and Back to movies clears it', (tester) async {
    final app = await playThenLeave(tester);
    app.clock.tickAt(seconds(5000));
    await tester.pumpAndSettle();

    await app.openMovie(tester, nowPlayingMovie.title);
    expect(find.text(MovieTimerLayout.backToMoviesLabel), findsOneWidget);

    await tester.tap(find.text(MovieTimerLayout.backToMoviesLabel));
    await tester.pumpAndSettle();
    expect(playbackOf(tester).status, PlaybackStatus.notStarted);
    expect(nowPlayingBar, findsNothing);
  });
}
