import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/scare_list_card.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/platform_call_recorder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../navigation/now_playing_harness.dart';
import '../settings/general_harness.dart';
import '../watch_movie.dart';
import 'movie_page_harness.dart';
import 'scare_reveal_harness.dart';
import 'settings_screen_harness.dart' show useReduceMotion;

void main() {
  testWidgets('#422 AC-15: off, the list is full height on the first frame '
      'and never scrolls the page', (tester) async {
    usePhone(tester, revealPhone);
    final movie = movieWithScareCount(24);
    await AppHarness([movie]).pump(tester);

    await tester.tap(find.widgetWithText(MovieRow, movie.title));
    await tester.pump();

    // Offstage too: the first frame only measures the shared header.
    final card = find.byType(ScareListCard, skipOffstage: false);
    final firstHeight = tester.getSize(card).height;
    expect(firstHeight, 62 + 24 * 62);

    await tester.pumpAndSettle();
    expect(tester.getSize(card).height, firstHeight);
    expect(offsetOf(tester), 0);
  });

  for (final spoilerFree in [false, true]) {
    final mode = spoilerFree ? 'on' : 'off';

    testWidgets('#422 AC-20: $mode, opening and closing the list never '
        'scrolls, vibrates or makes a sound', (tester) async {
      usePhone(tester, revealPhone);
      final calls = PlatformCallRecorder.start(tester);
      final app = await openMoviePage(
        tester,
        longMovie,
        spoilerFree: spoilerFree,
      );

      for (var tap = 0; tap < 3; tap++) {
        await tapListHeader(tester);
        expect(offsetOf(tester), 0);
      }

      expect(app.tapFeedback.tapCount, 0);
      expect(app.hapticDevice.vibrations, 0);
      expect(calls.haptics, isEmpty);
      expect(calls.sounds, 0);
    });

    testWidgets('#422 AC-20: $mode, opening one row still scrolls it into '
        'view', (tester) async {
      usePhone(tester, revealPhone);
      await openMoviePage(tester, longMovie, spoilerFree: spoilerFree);
      if (spoilerFree) await tapListHeader(tester);
      final row = tileFromEnd(3);
      await placeTileBottom(tester, row);
      final before = offsetOf(tester);

      await tapRow(tester, row);
      await tester.pumpAndSettle();

      expect(offsetOf(tester), greaterThan(before));
      expectShown(tester, row);
    });

    testWidgets('#422 AC-21: $mode, a tap mid-animation wins', (tester) async {
      await openMoviePage(tester, mixedMovie, spoilerFree: spoilerFree);

      await tester.tap(listHeader);
      await tester.pump();
      await tester.pump(AppMotion.move ~/ 2);
      expect(tester.hasRunningAnimations, isTrue);
      await tapListHeader(tester);

      expect(tester.takeException(), isNull);
      expect(scareRows, spoilerFree ? findsNothing : findsNWidgets(3));
    });

    testWidgets('#422 AC-21: $mode with reduce motion, the list opens and '
        'closes at once', (tester) async {
      useReduceMotion(tester);
      await openMoviePage(tester, mixedMovie, spoilerFree: spoilerFree);

      for (final opens in [spoilerFree, !spoilerFree]) {
        await tester.tap(listHeader);
        await tester.pump();

        expect(scareRows, opens ? findsNWidgets(3) : findsNothing);
        expect(
          tester.getSize(find.byType(ScareListCard)).height,
          opens ? 62 + 3 * 62 : 62,
        );
      }
    });

    testWidgets('#422 AC-23: $mode, the clock of another movie leaves the '
        'list as the viewer set it', (tester) async {
      final app = AppHarness([nowPlayingMovie, mixedMovie]);
      await storeSpoilerFree(app, value: spoilerFree);
      await app.pump(tester);
      await app.openMovie(tester, nowPlayingMovie.title);
      await watchMovie(tester);
      await app.systemBack(tester);
      await app.openMovie(tester, mixedMovie.title);
      await tapListHeader(tester);
      final asSet = spoilerFree ? findsNWidgets(3) : findsNothing;
      expect(scareRows, asSet);

      for (final second in [10, 20, 140]) {
        app.clock.tickAt(seconds(second));
        await tester.pumpAndSettle();
        expect(scareRows, asSet);
      }
      expect(nowPlayingBar, findsOneWidget);
    });
  }
}
