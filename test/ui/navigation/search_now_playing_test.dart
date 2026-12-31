import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_progress_ring.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/scare_at.dart';
import '../components/now_playing_bar_harness.dart';
import '../screens/movies_screen_harness.dart';
import 'now_playing_harness.dart';

NowPlayingBar _bar(WidgetTester tester) =>
    tester.widget<NowPlayingBar>(nowPlayingBar);

void main() {
  testWidgets('AC-25: search hides the now-playing bar; closing brings it '
      'back still counting, and the timer never resets', (tester) async {
    final app = await playThenLeave(tester);
    expect(nowPlayingBar, findsOneWidget);

    await openSearch(tester);
    expect(nowPlayingBar, findsNothing);
    app.clock.tickAt(seconds(20));
    await tester.pump();

    await closeSearch(tester);

    expect(nowPlayingBar, findsOneWidget);
    expect(playbackOf(tester).isPlaying, isTrue);
    expect(playbackOf(tester).elapsed, seconds(20));
    expect(find.text('01:50'), findsOneWidget);
  });

  testWidgets('AC-26: the slot hands the bar PlaybackController.progress on '
      'each tick', (tester) async {
    final app = await playThenLeave(tester);
    expect(_bar(tester).progress, playbackOf(tester).progress);

    app.clock.tickAt(seconds(2500));
    await tester.pump();

    expect(_bar(tester).progress, 0.5);
    expect(_bar(tester).progress, playbackOf(tester).progress);
    final ring = tester.widget<NowPlayingProgressRing>(
      find.byType(NowPlayingProgressRing),
    );
    expect(ring.progress, 0.5);
  });

  testWidgets('AC-27: another movie\'s screen keeps its own bar while search '
      'is open', (tester) async {
    final app = await playThenLeave(tester);
    await searchMovies(tester, otherMovie.title);

    await app.openMovie(tester, otherMovie.title);

    expect(find.byType(MovieScreen), findsOneWidget);
    expect(nowPlayingBar, findsOneWidget);
  });

  testWidgets('AC-28: paused exactly at a scare, the bar shows paused as '
      'before', (tester) async {
    final app = await playThenLeave(tester);
    app.clock.tickAt(seconds(130));
    await tester.pump();

    playbackOf(tester).pause();
    await tester.pumpAndSettle();

    expect(toggleGlyph(AppGlyph.play), findsOneWidget);
    expect(find.text('Paused'), findsOneWidget);
  });
}
