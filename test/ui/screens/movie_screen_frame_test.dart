import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/now_playing_screen_frame.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/now_playing_slot.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_idle_layout.dart';

import '../app_harness.dart';
import '../navigation/now_playing_harness.dart';
import '../watch_movie.dart';

Finder _inFrame(Finder finder) =>
    find.descendant(of: find.byType(NowPlayingScreenFrame), matching: finder);

void main() {
  testWidgets('#298 AC-3: another movie\'s screen shows the bar at the '
      'bottom of the frame, with no gap, above the content', (tester) async {
    final app = await playThenLeave(tester);
    await app.openMovie(tester, otherMovie.title);

    expect(_inFrame(find.byType(MovieIdleLayout)), findsOneWidget);
    expect(_inFrame(nowPlayingBar), findsOneWidget);
    final slot = tester.widget<NowPlayingSlot>(
      _inFrame(find.byType(NowPlayingSlot)),
    );
    expect(slot.gapBelow, NowPlayingBar.noGap);
    expect(nowPlayingBar.hitTestable(), findsOneWidget);
  });

  testWidgets('#298 AC-4: with nothing playing, the frame shows an empty '
      'slot', (tester) async {
    final app = AppHarness([nowPlayingMovie, otherMovie]);
    await app.pump(tester);
    await app.openMovie(tester, otherMovie.title);

    expect(_inFrame(find.byType(MovieIdleLayout)), findsOneWidget);
    expect(_inFrame(find.byType(NowPlayingSlot)), findsOneWidget);
    expect(nowPlayingBar, findsNothing);
  });

  testWidgets('#298 AC-8: the playing movie\'s own screen has no frame and '
      'no bar', (tester) async {
    final app = AppHarness([nowPlayingMovie]);
    await app.pump(tester);
    await app.openMovie(tester, nowPlayingMovie.title);
    await watchMovie(tester);

    expect(find.byType(MovieScreen), findsOneWidget);
    expect(find.byType(NowPlayingScreenFrame), findsNothing);
    expect(nowPlayingBar, findsNothing);
  });

  testWidgets('#298 AC-9: the idle screen keeps one ScreenHeader after the '
      'push from the list', (tester) async {
    final app = AppHarness([nowPlayingMovie]);
    await app.pump(tester);
    await app.openMovie(tester, nowPlayingMovie.title);

    expect(tester.takeException(), isNull);
    expect(_inFrame(find.byType(ScreenHeader)), findsOneWidget);
  });

  test('#298 AC-10: ARCHITECTURE.md names the frame for another movie\'s '
      'Movie screen', () {
    final architecture = File('docs/ARCHITECTURE.md').readAsStringSync();
    expect(
      architecture,
      contains(
        'NowPlayingScreenFrame shows at the bottom of every pushed screen '
        'with no tab bar (another movie\'s Movie screen, every Settings area '
        'screen and About)',
      ),
    );
    expect(architecture, contains('#247, #248, #298, #356)'));
  });
}
