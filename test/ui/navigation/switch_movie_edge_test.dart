import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/jump_scares/no_jump_scares_card.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../find_back_button.dart';
import '../watch_movie.dart';
import 'now_playing_harness.dart';
import 'switch_movie_harness.dart';

final _switchButton = find.text(SwitchMovieSheet.switchLabel);

const _backgroundAndBack = [
  AppLifecycleState.inactive,
  AppLifecycleState.hidden,
  AppLifecycleState.paused,
  AppLifecycleState.hidden,
  AppLifecycleState.inactive,
  AppLifecycleState.resumed,
];

void main() {
  testWidgets('EC-1: a double tap on switch opens one Ready', (tester) async {
    await openSheetOverOther(tester);

    await tester.tap(_switchButton);
    await tester.tap(_switchButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(readyScreen, findsOneWidget);
    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();
    expect(shownMovie(tester), same(otherMovie));
  });

  testWidgets('EC-2: A ending while the sheet is open still switches', (
    tester,
  ) async {
    final app = await openSheetOverOther(tester);
    app.clock.tickAt(seconds(5000));
    await tester.pump();

    await chooseOnSwitchSheet(tester);

    expect(tester.takeException(), isNull);
    expect(tester.widget<ReadyScreen>(readyScreen).movie, same(otherMovie));
    expect(playbackOf(tester).status, PlaybackStatus.notStarted);
  });

  testWidgets('EC-3: a switch after B is gone pushes nothing', (tester) async {
    await openSheetOverOther(tester);
    final screen = tester.element(find.byType(MovieScreen));
    Navigator.of(screen).removeRoute(ModalRoute.of(screen)!);
    await tester.pump();

    await chooseOnSwitchSheet(tester);

    expect(tester.takeException(), isNull);
    expect(readyScreen, findsNothing);
    expect(playbackOf(tester).status, PlaybackStatus.playing);
  });

  testWidgets('EC-5: A selected but never started is replaced without asking', (
    tester,
  ) async {
    final app = AppHarness([nowPlayingMovie, otherMovie]);
    await app.pump(tester);
    await app.openMovie(tester, nowPlayingMovie.title);
    await openReadyScreen(tester);
    await app.systemBack(tester);
    await app.systemBack(tester);
    await app.openMovie(tester, otherMovie.title);

    await openReadyScreen(tester);

    expect(switchSheet, findsNothing);
    expect(selectionOf(tester).value, same(otherMovie));
  });

  testWidgets('EC-6: browsing B then C and switching leaves only C', (
    tester,
  ) async {
    final third = movieWithScaresAt('Movie C', [seconds(3)]);
    final app = AppHarness([nowPlayingMovie, otherMovie, third]);
    await app.pump(tester);
    await app.openMovie(tester, nowPlayingMovie.title);
    await watchMovie(tester);
    await app.systemBack(tester);
    await app.openMovie(tester, otherMovie.title);
    await app.systemBack(tester);
    await app.openMovie(tester, third.title);

    await openSwitchSheet(tester);
    await chooseOnSwitchSheet(tester);

    expect(selectionOf(tester).value, same(third));
    expect(playbackOf(tester).status, PlaybackStatus.notStarted);
    expect(app.createdClocks, hasLength(1));
  });

  testWidgets('EC-7: a switch at A\'s scare time warns once for A, then B', (
    tester,
  ) async {
    final app = await browseOtherWhilePlaying(tester);
    app.clock.tickAt(seconds(130));
    await tester.pump();

    await openSwitchSheet(tester);
    await chooseOnSwitchSheet(tester);
    await tester.tap(find.text(ReadyScreen.startLabel));
    await tester.pumpAndSettle();
    app.clock.tickAt(seconds(9));
    await tester.pump();

    final [aScare, _] = nowPlayingMovie.jumpScares;
    expect(app.alert.warned, [aScare, otherMovie.jumpScares.single]);
  });

  testWidgets('EC-9: backgrounding with the sheet open changes nothing', (
    tester,
  ) async {
    await openSheetOverOther(tester);

    for (final state in _backgroundAndBack) {
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(switchSheet, findsOneWidget);
    expect(playbackOf(tester).status, PlaybackStatus.playing);
    expect(selectionOf(tester).value, same(nowPlayingMovie));
  });

  testWidgets('EC-10, #307 E-2: a movie with no scares keeps the bar but '
      'offers no switch, and playback is untouched', (tester) async {
    final calm = movieWithScaresAt('Calm', []);
    final app = AppHarness([nowPlayingMovie, calm]);
    await app.pump(tester);
    await app.openMovie(tester, nowPlayingMovie.title);
    await watchMovie(tester);
    await app.systemBack(tester);
    await app.openMovie(tester, calm.title);

    expect(find.byType(JumpScareTile), findsNothing);
    expect(nowPlayingBar, findsOneWidget);
    expect(find.byType(NoJumpScaresCard), findsOneWidget);
    expect(find.text(MovieScreen.watchLabel), findsNothing);
    await tester.tap(find.byType(NoJumpScaresCard));
    await tester.pumpAndSettle();
    expect(switchSheet, findsNothing);
    expect(find.byType(ReadyScreen), findsNothing);
    expect(playbackOf(tester).status, PlaybackStatus.playing);
    expect(selectionOf(tester).value, same(nowPlayingMovie));
  });
}
