import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/scare_at.dart';
import '../activate.dart';
import '../components/skip_button_finders.dart';
import '../find_back_button.dart';
import 'end_movie_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'step_picker_slide_harness.dart';
import 'timer_nodes.dart';

/// Long enough to start the picker's exit, and too short to end it.
const _partOfFade = Duration(milliseconds: 60);

void main() {
  for (final (moment, wait) in [
    ('while the picker fades out', _partOfFade),
    ('once the picker is gone', AppMotion.quick * 2),
  ]) {
    for (final movesFirst in [false, true]) {
      testWidgets(
        '#526 AC-21: lifting $moment after Back picks nothing, moving '
        'to another option first: $movesFirst',
        (tester) async {
          final app = await startSkippingAt(tester, seconds(90));
          final expectNothingPicked = watchForPicks(tester, app);
          final finger = await holdOpen(tester, skipBack);
          await finger.slideTo(tester, 15);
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
        },
      );
    }
  }

  for (final (name, liftsOverButton) in [
    ('where an option was', false),
    ('on "Back to movies"', true),
  ]) {
    testWidgets('#526 AC-22: lifting $name after the movie finishes does '
        'nothing', (tester) async {
      final app = await startSkippingAt(tester, seconds(177));
      final expectNoneSaved = watchForSaves(tester, app);
      final finger = await holdOpen(tester, skipForward);
      await finger.slideTo(tester, 15);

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

  testWidgets('#526 AC-26: lifting after another finger left the timer picks '
      'nothing', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    final expectNoneSaved = watchForSaves(tester, app);
    final finger = await holdOpen(tester, skipBack);
    await finger.slideTo(tester, 15);

    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();
    expect(find.byType(MovieScreen), findsNothing);
    await finger.lift(tester);

    expectNoneSaved();
  });

  for (final (name, node, action) in [
    (
      'dismisses the picker',
      find.semantics.byLabel('Skip back by'),
      SemanticsAction.dismiss,
    ),
    ('activates play/pause', playPauseNode, SemanticsAction.tap),
  ]) {
    testWidgets('#526 AC-26: lifting after a screen reader $name picks '
        'nothing', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = await startSkippingAt(tester, seconds(90));
      final expectNoneSaved = watchForSaves(tester, app);
      final finger = await holdOpen(tester, skipBack);
      await finger.slideTo(tester, 15);

      await activate(tester, node, action);
      expect(stepPicker, findsNothing);
      await finger.lift(tester);

      expectNoneSaved();
      expect(skipNumbers(tester), ['5', '5']);
      semantics.dispose();
    });
  }
}
