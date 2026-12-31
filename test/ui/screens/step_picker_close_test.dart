import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/timer/elapsed_line.dart';
import 'package:scaredy_cat/ui/components/timer/next_scare_details.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../find_back_button.dart';
import '../record_platform_messages.dart';
import 'end_movie_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';

final _elsewhere = {
  'the back arrow': skipBack,
  'the forward arrow': skipForward,
  'play/pause': find.byType(PlaybackControl),
  'the "…" button': endMenu,
  'the ring': find.byType(ElapsedLine),
  'the description': find.byType(NextScareDetails),
  'the title': find.text(withRuntime.title),
};

void main() {
  for (final MapEntry(key: name, value: place) in _elsewhere.entries) {
    testWidgets('#403 AC-20: a tap on $name only closes the picker', (
      tester,
    ) async {
      final app = await startSkippingAt(tester, seconds(90));
      final before = timerState(tester, app);
      await holdArrow(tester, skipBack);
      app.tapFeedback.reset();
      final announced = recordAnnouncements(tester);

      await tester.tap(place, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(stepPicker, findsNothing);
      expect(timerState(tester, app), before);
      expect(isMenuOpen(tester), isFalse);
      expect(endSheet, findsNothing);
      expect(app.tapFeedback.tapCount, 0);
      expect(announced, isEmpty);
    });
  }

  testWidgets('#403 AC-20: a tap on empty space only closes the picker', (
    tester,
  ) async {
    final app = await startSkippingAt(tester, seconds(90));
    final before = timerState(tester, app);
    await holdArrow(tester, skipBack);

    final screen = tester.getRect(find.byType(MovieTimerLayout));
    await tester.tapAt(screen.centerRight - const Offset(5, 0));
    await tester.pumpAndSettle();

    expect(stepPicker, findsNothing);
    expect(timerState(tester, app), before);
  });

  testWidgets('#403 AC-20: the next tap on each control works', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    Future<void> closeThenTap(Finder control) async {
      await holdArrow(tester, skipBack);
      for (var tap = 0; tap < 2; tap++) {
        await tester.tap(control, warnIfMissed: false);
        await tester.pumpAndSettle();
      }
    }

    await closeThenTap(skipBack);
    expect(app.clock.elapsed, seconds(85));
    await closeThenTap(skipForward);
    expect(app.clock.elapsed, seconds(90));
    await closeThenTap(find.byType(PlaybackControl));
    expect(app.clock.isRunning, isFalse);
    await closeThenTap(endMenu);
    expect(isMenuOpen(tester), isTrue);
  });

  for (final (name, held, other) in [
    ('forward', skipBack, skipForward),
    ('back', skipForward, skipBack),
  ]) {
    testWidgets('#403 AC-21: holding $name closes the other picker and opens '
        'none', (tester) async {
      final app = await startSkippingAt(tester, seconds(90));
      final before = timerState(tester, app);
      await holdArrow(tester, held);
      app.tapFeedback.reset();

      await holdArrow(tester, other);

      expect(stepPicker, findsNothing);
      expect(app.tapFeedback.tapCount, 0);
      expect(timerState(tester, app), before);
    });
  }

  testWidgets('#403 AC-22: system Back closes the picker, and a second one '
      'leaves', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    final before = timerState(tester, app);
    await holdArrow(tester, skipBack);

    await app.systemBack(tester);
    expect(stepPicker, findsNothing);
    expect(timerState(tester, app), before);

    await app.systemBack(tester);
    expect(find.byType(MovieScreen), findsNothing);
  });

  testWidgets('#403 AC-23: "<" leaves in one tap, and the timer reopens with '
      'no picker', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    final before = timerState(tester, app);
    await holdArrow(tester, skipBack);

    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();
    expect(find.byType(MovieScreen), findsNothing);

    await app.openMovie(tester, withRuntime.title);
    expect(stepPicker, findsNothing);
    expect(timerState(tester, app), before);
  });

  testWidgets('#403 AC-24: the picker goes when the movie finishes, and "Back '
      'to movies" works in one tap', (tester) async {
    final app = await startSkippingAt(tester, seconds(177));
    await holdArrow(tester, skipForward);

    app.clock.tickAt(seconds(180));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(stepPicker, findsNothing);
    expect(app.preferenceStore.containsKey('skip_forward_amount'), isFalse);

    await tester.tap(backToMovies);
    await tester.pumpAndSettle();
    expect(find.byType(MovieScreen), findsNothing);
  });

  testWidgets('#403 AC-24: once the picker went with a finished movie, one '
      'system Back leaves', (tester) async {
    final app = await startSkippingAt(tester, seconds(177));
    await holdArrow(tester, skipForward);
    app.clock.tickAt(seconds(180));
    await tester.pumpAndSettle();

    await app.systemBack(tester);

    expect(find.byType(MovieScreen), findsNothing);
  });

  testWidgets('#403 AC-24: a finger still on an arrow when the movie finishes '
      'opens nothing', (tester) async {
    final app = await startSkippingAt(tester, seconds(177));
    const beforeFinish = Duration(milliseconds: 450);
    final finger = await tester.press(skipForward);
    await tester.pump(beforeFinish);

    app.clock.tickAt(seconds(180));
    await tester.pump();
    await tester.pump(kLongPressTimeout - beforeFinish);
    await tester.pumpAndSettle();
    await finger.up();
    await tester.pumpAndSettle();

    expect(stepPicker, findsNothing);
    expect(app.tapFeedback.tapCount, 0);
  });
}
