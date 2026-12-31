import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/now_playing_slot.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../large_text_phone.dart';
import '../screens/about_screen_harness.dart';
import 'now_playing_harness.dart';

Finder _inAbout(Finder finder) =>
    find.descendant(of: find.byType(AboutScreen), matching: finder);

final _scrollable = _inAbout(find.byType(Scrollable));

void main() {
  testWidgets('#248 AC-10: while a movie plays, About shows the bar at the '
      'bottom with no gap, and it opens the movie with playback unchanged', (
    tester,
  ) async {
    await playThenLeave(tester);
    await openAboutFromSettings(tester);

    expect(_inAbout(nowPlayingBar), findsOneWidget);
    final slot = tester.widget<NowPlayingSlot>(
      _inAbout(find.byType(NowPlayingSlot)),
    );
    expect(slot.gapBelow, NowPlayingBar.noGap);
    final elapsed = playbackOf(tester).elapsed;

    await tester.tap(_inAbout(nowPlayingBar));
    await tester.pumpAndSettle();

    expect(find.byType(MovieScreen), findsOneWidget);
    expect(playbackOf(tester).isPlaying, isTrue);
    expect(playbackOf(tester).elapsed, elapsed);
  });

  testWidgets('#248 AC-10: with nothing playing, About shows no bar', (
    tester,
  ) async {
    await openAbout(tester);

    expect(nowPlayingBar, findsNothing);
  });

  testWidgets('#248 AC-11: at large text with a movie playing, the build '
      'info scrolls clear of the now-playing bar', (tester) async {
    useLargeTextOnPhone(tester);
    await playThenLeave(tester);
    await openAboutFromSettings(tester);

    // From near the top: at this size the bar covers the middle.
    await tester.flingFrom(
      tester.getTopLeft(_scrollable) + const Offset(60, 60),
      const Offset(0, -3000),
      3000,
    );
    await tester.pumpAndSettle();

    final position = tester.state<ScrollableState>(_scrollable).position;
    expect(position.maxScrollExtent, greaterThan(0));
    expect(position.pixels, position.maxScrollExtent);
    final buildInfo = _inAbout(find.textContaining('Build time unknown'));
    expect(
      tester.getBottomLeft(buildInfo).dy,
      lessThanOrEqualTo(tester.getTopLeft(_inAbout(nowPlayingBar)).dy),
    );
  });
}
