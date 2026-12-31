import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';
import 'now_playing_harness.dart';
import 'switch_movie_harness.dart';

void _expectAUntouched(WidgetTester tester, PlaybackStatus status) {
  expect(playbackOf(tester).status, status);
  expect(playbackOf(tester).elapsed, seconds(5));
  expect(selectionOf(tester).value, same(nowPlayingMovie));
}

void main() {
  for (final paused in [false, true]) {
    testWidgets('AC-7: Watch Movie on B while A is '
        '${paused ? 'paused' : 'playing'} asks first', (tester) async {
      await openSheetOverOther(tester, paused: paused);

      expect(find.text(SwitchMovieSheet.heading), findsOneWidget);
      expect(find.text(SwitchMovieSheet.body('Movie A')), findsOneWidget);
      expect(readyScreen, findsNothing);
    });
  }

  testWidgets('AC-8: Keep current movie closes the sheet and changes nothing', (
    tester,
  ) async {
    await openSheetOverOther(tester);

    await chooseOnSwitchSheet(tester, label: SwitchMovieSheet.keepLabel);

    expect(switchSheet, findsNothing);
    expect(shownMovie(tester), same(otherMovie));
    _expectAUntouched(tester, PlaybackStatus.playing);
  });

  final cancels = <String, Future<void> Function(WidgetTester)>{
    'a scrim tap': (tester) => tester.tapAt(const Offset(180, 20)),
    'a swipe down': (tester) => tester.fling(
      find.text(SwitchMovieSheet.heading),
      const Offset(0, 500),
      1000,
    ),
    'system back': (tester) => tester.binding.handlePopRoute(),
  };
  for (final MapEntry(key: name, value: cancel) in cancels.entries) {
    testWidgets('AC-9: $name counts as Keep current movie', (tester) async {
      await openSheetOverOther(tester);

      await cancel(tester);
      await tester.pumpAndSettle();

      expect(switchSheet, findsNothing);
      expect(readyScreen, findsNothing);
      expect(shownMovie(tester), same(otherMovie));
      _expectAUntouched(tester, PlaybackStatus.playing);
    });
  }

  testWidgets('AC-10: Stop and watch this one ends A and opens Ready for B', (
    tester,
  ) async {
    final app = await openSheetOverOther(tester);

    await chooseOnSwitchSheet(tester);
    app.clock.tickAt(seconds(4001));
    await tester.pump();

    expect(switchSheet, findsNothing);
    expect(tester.widget<ReadyScreen>(readyScreen).movie, same(otherMovie));
    expect(selectionOf(tester).value, same(otherMovie));
    expect(playbackOf(tester).status, PlaybackStatus.notStarted);
    expect(app.alert.warned, isEmpty);
  });

  testWidgets('AC-11: Start after a switch runs B from 0:00', (tester) async {
    final app = await openSheetOverOther(tester);
    await chooseOnSwitchSheet(tester);

    await tester.tap(find.text(ReadyScreen.startLabel));
    await tester.pumpAndSettle();
    expect(find.text('Elapsed 0:00:00'), findsOneWidget);
    app.clock.tickAt(seconds(9));
    await tester.pump();

    expect(shownMovie(tester), same(otherMovie));
    expect(app.alert.warned, [otherMovie.jumpScares.single]);
  });

  testWidgets('AC-14: with A finished, Watch Movie on B skips the sheet', (
    tester,
  ) async {
    final app = await playThenLeave(tester);
    app.clock.tickAt(seconds(5000));
    await tester.pumpAndSettle();
    await app.openMovie(tester, otherMovie.title);
    expect(find.text('The movie is over'), findsOneWidget);

    await openSwitchSheet(tester);

    expect(switchSheet, findsNothing);
    expect(tester.widget<ReadyScreen>(readyScreen).movie, same(otherMovie));
  });

  testWidgets('AC-15: with nothing playing, Watch Movie opens Ready', (
    tester,
  ) async {
    final app = AppHarness([nowPlayingMovie, otherMovie]);
    await app.pump(tester);
    await app.openMovie(tester, otherMovie.title);

    await openReadyScreen(tester);

    expect(switchSheet, findsNothing);
    expect(readyScreen, findsOneWidget);
  });
}
