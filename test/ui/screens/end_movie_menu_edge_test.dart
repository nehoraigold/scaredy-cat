import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_menu_button.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';

import '../../fakes/scare_at.dart';
import '../timer_harness.dart';
import 'end_movie_harness.dart';

final _ring = find.byType(TimerRing);
final _more = find.bySemanticsLabel(EndMovieMenuButton.moreLabel);
final _end = find.bySemanticsLabel(EndMovieMenuButton.endLabel);

Future<void> _closeMenu(WidgetTester tester) async {
  await tester.tapAt(tester.getCenter(_ring));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('AC-10: screen readers hear More options, then End movie, '
      'which they can dismiss', (tester) async {
    final handle = tester.ensureSemantics();
    await startWatching(tester, endMovie);
    expect(
      tester.getSemantics(_more),
      isSemantics(
        label: EndMovieMenuButton.moreLabel,
        isButton: true,
        hasTapAction: true,
        hasDismissAction: false,
      ),
    );
    expect(_end, findsNothing);

    tester.semantics.tap(find.semantics.byLabel(EndMovieMenuButton.moreLabel));
    await tester.pumpAndSettle();
    expect(_more, findsNothing);
    expect(
      tester.getSemantics(_end),
      isSemantics(
        label: EndMovieMenuButton.endLabel,
        isButton: true,
        hasTapAction: true,
        hasDismissAction: true,
      ),
    );

    tester.semantics.dismiss(
      find.semantics.byLabel(EndMovieMenuButton.endLabel),
    );
    await tester.pumpAndSettle();
    expect(isMenuOpen(tester), isFalse);
    expect(_end, findsNothing);
    expect(endSheet, findsNothing);
    handle.dispose();
  });

  testWidgets('E-1: fast taps end in the state of the last tap', (
    tester,
  ) async {
    await startWatching(tester, endMovie);
    for (var i = 0; i < 5; i++) {
      await tester.tap(endMenu);
      await tester.pump(const Duration(milliseconds: 30));
      await tester.tapAt(tester.getCenter(_ring));
      await tester.pump(const Duration(milliseconds: 30));
    }
    await tester.tap(endMenu);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(isMenuOpen(tester), isTrue);
    expect(endSheet, findsNothing);
  });

  testWidgets('E-3: the menu never pauses, vibrates or skips a scare', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);
    await openEndMenu(tester);
    await _closeMenu(tester);
    expect(playbackOf(tester).elapsed, Duration.zero);
    expect(app.alert.warned, isEmpty);

    await tickTo(tester, app, seconds(60));
    expect(app.alert.warned, [endMovie.jumpScares.first]);
    await openEndMenu(tester);
    await _closeMenu(tester);

    expect(app.alert.warned, [endMovie.jumpScares.first]);
    expect(app.hapticDevice.vibrations, 0);
    expect(playbackOf(tester).status, PlaybackStatus.playing);
    expect(playbackOf(tester).elapsed, seconds(60));
    expect(playbackOf(tester).nextJumpScare, same(endMovie.jumpScares.last));
  });

  testWidgets('E-4: while paused, a tap on resume only closes the menu', (
    tester,
  ) async {
    await startWatching(tester, endMovie);
    await tapPlaybackControl(tester);
    await openEndMenu(tester);

    await tapPlaybackControl(tester);

    expect(isMenuOpen(tester), isFalse);
    expect(playbackOf(tester).status, PlaybackStatus.paused);
  });

  testWidgets('E-5: ticks and pause or play keep the menu open', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);
    await openEndMenu(tester);

    await tickTo(tester, app, seconds(5));
    expect(isMenuOpen(tester), isTrue);
    playbackOf(tester).pause();
    await tester.pumpAndSettle();
    expect(isMenuOpen(tester), isTrue);
    playbackOf(tester).start();
    await tester.pumpAndSettle();

    expect(isMenuOpen(tester), isTrue);
  });

  testWidgets('E-12: with the menu closed, pause still pauses', (tester) async {
    await startWatching(tester, endMovie);

    await tapPlaybackControl(tester);

    expect(playbackOf(tester).status, PlaybackStatus.paused);
  });
}
