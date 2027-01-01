import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/timer/elapsed_line.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/scare_at.dart';
import '../activate.dart';
import '../components/skip_button_finders.dart';
import '../find_back_button.dart';
import 'end_movie_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'step_picker_press_harness.dart';
import 'step_picker_slide_harness.dart';
import 'timer_nodes.dart';

/// What closes the back arrow's picker while a finger presses an option.
final _closers = <String, Future<void> Function(WidgetTester)>{
  'another finger taps outside': (tester) =>
      tester.tap(find.byType(ElapsedLine), warnIfMissed: false),
  'another finger leaves the timer': (tester) => tester.tap(screenBackButton),
  'a screen reader dismisses the picker': (tester) => activate(
    tester,
    find.semantics.byLabel('Skip back by'),
    SemanticsAction.dismiss,
  ),
  'a screen reader activates play/pause': (tester) =>
      activate(tester, playPauseNode, SemanticsAction.tap),
};

void main() {
  for (final (moment, wait) in [
    ('while the picker fades out', AppMotion.quick ~/ 2),
    ('once the picker is gone', AppMotion.quick * 2),
  ]) {
    for (final movesFirst in [false, true]) {
      testWidgets('#533 AC-16: a pressing finger that lifts $moment after Back '
          'picks nothing, moving first: $movesFirst', (tester) async {
        final app = await startSkippingAt(tester, seconds(90));
        final expectNothingPicked = watchForPicks(tester, app);
        await holdArrow(tester, skipBack);
        final finger = await pressOption(tester, 15);
        final other = tester.getCenter(stepOption(30));

        await tester.binding.handlePopRoute();
        await tester.pump();
        await tester.pump(wait);
        if (movesFirst) {
          await finger.moveTo(other);
          await tester.pump();
        }
        if (stepPicker.evaluate().isNotEmpty) expectMarked(tester, 15);
        await finger.lift(tester);

        expect(stepPicker, findsNothing);
        expectNothingPicked();
        expect(find.byType(MovieScreen), findsOneWidget);
        await app.systemBack(tester);
        expect(find.byType(MovieScreen), findsNothing);
      });
    }
  }

  for (final (name, liftsOverButton) in [
    ('where the option was', false),
    ('on "Back to movies"', true),
  ]) {
    testWidgets('#533 AC-17: a pressing finger that lifts $name after the '
        'movie finishes does nothing', (tester) async {
      final app = await startSkippingAt(tester, seconds(177));
      final expectNoneSaved = watchForSaves(tester, app);
      await holdArrow(tester, skipForward);
      final finger = await pressOption(tester, 15);

      app.clock.tickAt(seconds(180));
      await tester.pumpAndSettle();
      expect(stepPicker, findsNothing);
      if (liftsOverButton) {
        await finger.slideToPlace(tester, tester.getCenter(backToMovies));
      }
      await finger.lift(tester);

      expectNoneSaved();
      expect(find.byType(MovieScreen), findsOneWidget);
      expect(backToMovies, findsOneWidget);
    });
  }

  testWidgets('#533 AC-18: a press the system cancels picks nothing, and the '
      'next one works', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    final expectNothingPicked = watchForPicks(tester, app);
    await holdArrow(tester, skipBack);
    final finger = await pressOption(tester, 15);

    await finger.cancel();
    await tester.pumpAndSettle();
    expectMarkedLook(tester, null);
    expectNothingPicked();
    expectOpenOver(tester, skipBack);

    final next = await pressOption(tester, 30);
    expectMarkedLook(tester, 30);
    await next.lift(tester);
    expect(skipNumbers(tester), ['30', '5']);
  });

  for (final MapEntry(key: name, value: close) in _closers.entries) {
    testWidgets('#533 AC-19: once $name, the pressing finger picks nothing', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final app = await startSkippingAt(tester, seconds(90));
      final expectNoneSaved = watchForSaves(tester, app);
      await holdArrow(tester, skipBack);
      final finger = await pressOption(tester, 15);

      await close(tester);
      await tester.pumpAndSettle();
      expect(stepPicker, findsNothing);
      await finger.lift(tester);

      expectNoneSaved();
      semantics.dispose();
    });
  }

  for (final (name, arrow) in skipArrows) {
    testWidgets('#533 AC-20: a pressing finger whose picker closed does '
        'nothing in the $name picker opened next', (tester) async {
      final app = await startSkippingAt(tester, seconds(90));
      final expectNothingPicked = watchForPicks(tester, app);
      await holdArrow(tester, skipBack);
      final old = await pressOption(tester, 15);
      await app.systemBack(tester);
      await holdArrow(tester, arrow);

      await old.slideTo(tester, 15);
      expectMarkedLook(tester, null);
      await old.lift(tester);
      expectNothingPicked();
      expectOpenOver(tester, arrow);

      final fresh = await pressOption(tester, 30);
      expectMarkedLook(tester, 30);
      await fresh.lift(tester);
      expect(skipNumbers(tester), contains('30'));
    });
  }

  testWidgets('#533 AC-21: reopened right after a press picked, the picker '
      'marks nothing until the next press', (tester) async {
    await startSkippingAt(tester, seconds(90));
    await holdArrow(tester, skipBack);
    final first = await pressOption(tester, 15);
    await first.up();
    await tester.pump();

    await holdArrow(tester, skipBack);
    expectMarkedLook(tester, null);
    expect(selectedStep(tester), 15);

    final second = await pressOption(tester, 30);
    expectMarkedLook(tester, 30);
    await second.lift(tester);
    expect(stepPicker, findsNothing);
    expect(skipNumbers(tester), ['30', '5']);
  });
}
