import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/timer/elapsed_line.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../find_back_button.dart';
import 'end_movie_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'step_picker_slide_harness.dart';

/// Where letting go picks nothing.
final _elsewhere = <String, Offset Function(WidgetTester)>{
  'the held arrow': (tester) => tester.getCenter(skipBack),
  "the capsule's padding": (tester) =>
      tester.getRect(stepPicker).centerLeft +
      const Offset(AppSpacing.xs / 2, 0),
  'the other arrow': (tester) => tester.getCenter(skipForward),
  'play/pause': (tester) => tester.getCenter(find.byType(PlaybackControl)),
  'the ring': (tester) => tester.getCenter(find.byType(ElapsedLine)),
  'the "…" button': (tester) => tester.getCenter(endMenu),
  '"<"': (tester) => tester.getCenter(screenBackButton),
  'empty space': (tester) =>
      tester.getRect(find.byType(MovieTimerLayout)).centerRight -
      const Offset(5, 0),
};

void main() {
  testWidgets('#526 AC-17: lifting without moving picks nothing', (
    tester,
  ) async {
    final app = await startSkippingAt(tester, seconds(90));
    final expectNothingPicked = watchForPicks(tester, app);

    final finger = await holdOpen(tester, skipBack);
    await finger.lift(tester);

    expectNothingPicked();
    expectOpenOver(tester, skipBack);
  });

  for (final MapEntry(key: name, value: place) in _elsewhere.entries) {
    testWidgets('#526 AC-17, AC-18: sliding off 15 and letting go on $name '
        'does nothing', (tester) async {
      final app = await startSkippingAt(tester, seconds(90));
      final expectNothingPicked = watchForPicks(tester, app);
      final finger = await holdOpen(tester, skipBack);
      await finger.slideTo(tester, 15);

      await finger.slideToPlace(tester, place(tester));
      expectMarked(tester, null);
      await finger.lift(tester);

      expectNothingPicked();
      expectOpenOver(tester, skipBack);
      expectMarked(tester, null);
      expect(find.byType(MovieScreen), findsOneWidget);
      expect(isMenuOpen(tester), isFalse);
      expect(app.tapFeedback.tapCount, 1);
    });
  }

  testWidgets('#526 AC-19: after letting go elsewhere, a tap on an option '
      'picks it', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    final finger = await holdOpen(tester, skipBack);
    await finger.slideTo(tester, 15);
    await finger.slideToPlace(tester, tester.getCenter(skipForward));
    await finger.lift(tester);

    await tester.tap(stepOption(30));
    await tester.pumpAndSettle();

    expect(stepPicker, findsNothing);
    expect(timerState(tester, app), [
      seconds(90),
      true,
      ['30', '5'],
    ]);
  });

  testWidgets('#526 AC-19: after letting go elsewhere, a tap outside only '
      'closes the picker', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    final expectNothingPicked = watchForPicks(tester, app);
    final finger = await holdOpen(tester, skipBack);
    await finger.slideToPlace(tester, tester.getCenter(skipForward));
    await finger.lift(tester);

    await tester.tap(find.byType(PlaybackControl), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(stepPicker, findsNothing);
    expectNothingPicked();
  });

  testWidgets('#526 AC-20: a touch the system cancels picks nothing, and the '
      'picker still works', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    final expectNothingPicked = watchForPicks(tester, app);
    final finger = await holdOpen(tester, skipBack);
    await finger.slideTo(tester, 15);

    await finger.cancel();
    await tester.pumpAndSettle();
    expectMarked(tester, null);
    expectNothingPicked();
    expectOpenOver(tester, skipBack);

    await tester.tap(stepOption(30));
    await tester.pumpAndSettle();
    expect(skipNumbers(tester), ['30', '5']);
  });
}
