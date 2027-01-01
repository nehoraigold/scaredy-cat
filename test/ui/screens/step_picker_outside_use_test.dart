import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/long_movies.dart';
import '../../fakes/scare_at.dart';
import '../activate.dart';
import '../components/skip_button_finders.dart';
import '../record_platform_messages.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'timer_nodes.dart';

void main() {
  for (final (name, arrow) in skipArrows) {
    for (final (step, landed, announcement) in [
      (SemanticsAction.increase, minutes(15), 'Moved to 0:15:00'),
      (SemanticsAction.decrease, minutes(5), 'Moved to 0:05:00'),
    ]) {
      testWidgets('AC-9: ${step.name} on the ring moves the timer and closes '
          'the picker of the $name arrow', (tester) async {
        final app = await startWithSteps(
          tester,
          minutes(10),
          back: 15,
          forward: 30,
          movie: longMovie,
        );
        await holdArrow(tester, arrow);
        expectOpenOver(tester, arrow);
        final announced = recordAnnouncements(tester);

        await activate(tester, ringNode, step);

        expect(app.clock.elapsed, landed);
        expect(stepPicker, findsNothing);
        expect(skipNumbers(tester), ['15', '30']);
        expect(announced, [announcement]);
      });
    }
  }

  for (final (id, name, held, label, opened) in [
    ('AC-10', 'the other (forward)', skipBack, skipLabels.last, skipForward),
    ('AC-10', 'the other (back)', skipForward, skipLabels.first, skipBack),
    ('AC-11', 'the same (back)', skipBack, skipLabels.first, skipBack),
    ('AC-11', 'the same (forward)', skipForward, skipLabels.last, skipForward),
  ]) {
    testWidgets("$id: with a picker open, $name arrow's action leaves only "
        'its own picker open', (tester) async {
      final app = await startSkippingAt(tester, seconds(90));
      final before = timerState(tester, app);
      await holdArrow(tester, held);
      expectOpenOver(tester, held);
      app.tapFeedback.reset();

      await activateChangeSkip(tester, label);

      expectOpenOver(tester, opened);
      expect(app.tapFeedback.tapCount, 1);
      expect(timerState(tester, app), before);
    });
  }
}
