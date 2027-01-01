import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/long_movies.dart';
import '../../fakes/scare_at.dart';
import '../activate.dart';
import '../components/skip_button_finders.dart';
import 'menu_outside_use_harness.dart';
import 'ring_steps_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'timer_nodes.dart';

void main() {
  for (final (state, isOpen) in menuStates) {
    for (final (from, isPaused) in [('playing', false), ('paused', true)]) {
      testWidgets('AC-1: with the menu $state, play/pause toggles a $from '
          'timer and leaves the menu closed', (tester) async {
        final app = await startSkippingAt(
          tester,
          seconds(40),
          isPaused: isPaused,
        );
        final announced = await startListening(tester, app, isOpen: isOpen);

        await activate(tester, playPauseNode, SemanticsAction.tap);

        expectMenuClosed(tester);
        expectTimer(app, elapsed: seconds(40), isRunning: isPaused, haptics: 1);
        expect(announced, isEmpty);
        expect(warnings(app), isEmpty);
      });

      for (final (step, landed, announcement) in [
        (SemanticsAction.increase, minutes(15), 'Moved to 0:15:00'),
        (SemanticsAction.decrease, minutes(5), 'Moved to 0:05:00'),
      ]) {
        testWidgets('AC-3: with the menu $state, ${step.name} on the ring '
            'moves a $from timer and leaves the menu closed', (tester) async {
          final app = await startAt(tester, minutes(10), isPaused: isPaused);
          final announced = await startListening(tester, app, isOpen: isOpen);

          await activate(tester, ringNode, step);

          expectMenuClosed(tester);
          expectTimer(app, elapsed: landed, isRunning: !isPaused, haptics: 0);
          expect(announced, [announcement]);
          expect(warnings(app), [minutes(10)]);
        });
      }
    }

    for (final (label, landed, announcement) in [
      (skipLabels.first, seconds(35), 'Moved to 0:00:35'),
      (skipLabels.last, seconds(45), 'Moved to 0:00:45'),
    ]) {
      testWidgets('AC-2: with the menu $state, "$label" moves the timer and '
          'leaves the menu closed', (tester) async {
        final app = await startSkippingAt(tester, seconds(40));
        final announced = await startListening(tester, app, isOpen: isOpen);

        await activate(
          tester,
          find.semantics.byLabel(label),
          SemanticsAction.tap,
        );

        expectMenuClosed(tester);
        expectTimer(app, elapsed: landed, isRunning: true, haptics: 1);
        expect(announced, [announcement]);
        expect(warnings(app), isEmpty);
      });
    }

    for (final (label, arrow, second) in [
      (skipLabels.first, skipBack, 40),
      (skipLabels.first, skipBack, 0),
      (skipLabels.last, skipForward, 40),
    ]) {
      for (final (id, name, open) in [
        ('AC-4', '"change skip amount"', activateChangeSkip),
        ('AC-5', 'a long press', _longPress),
      ]) {
        testWidgets('$id: with the menu $state at $second s, $name on "$label" '
            'opens its picker and leaves the menu closed', (tester) async {
          final app = await startSkippingAt(tester, seconds(second));
          final announced = await startListening(tester, app, isOpen: isOpen);

          await open(tester, label);

          expectOpenOver(tester, arrow);
          expectMenuClosed(tester);
          expectTimer(
            app,
            elapsed: seconds(second),
            isRunning: true,
            haptics: 1,
          );
          expect(announced, isEmpty);
          expect(warnings(app), isEmpty);
        });
      }
    }

    testWidgets('AC-6: with the menu $state, "<" leaves at once', (
      tester,
    ) async {
      final app = await startSkippingAt(tester, seconds(40));
      final announced = await startListening(tester, app, isOpen: isOpen);

      await activate(
        tester,
        find.semantics.byLabel('Back'),
        SemanticsAction.tap,
      );

      expect(find.byType(MovieScreen), findsNothing);
      expectTimer(app, elapsed: seconds(40), isRunning: true, haptics: 0);
      expect(announced, isEmpty);
    });
  }
}

Future<void> _longPress(WidgetTester tester, String label) =>
    activate(tester, find.semantics.byLabel(label), SemanticsAction.longPress);
