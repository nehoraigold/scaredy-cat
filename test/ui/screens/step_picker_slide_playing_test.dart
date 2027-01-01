import 'package:flutter_test/flutter_test.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../timer_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'step_picker_slide_harness.dart';

void main() {
  testWidgets('#526 AC-29: a warning fires once under a sliding finger, which '
      'still picks', (tester) async {
    final app = await startSkippingAt(tester, seconds(50));
    final finger = await holdOpen(tester, skipBack);
    await finger.slideTo(tester, 15);

    await playOn(tester, app, 58);
    await tester.pumpAndSettle();
    expect(warnings(app), [seconds(60)]);
    expectMarked(tester, 15);
    await finger.lift(tester);

    expect(stepPicker, findsNothing);
    expect(warnings(app), [seconds(60)]);
    expect(timerState(tester, app), [
      seconds(58),
      true,
      ['15', '5'],
    ]);
  });

  testWidgets('#526 AC-30: an arrow that turns on under the finger still picks '
      "and doesn't skip", (tester) async {
    final app = await startSkippingAt(tester, Duration.zero);
    expect(isSkipEnabled(tester, skipBack), isFalse);
    final finger = await holdOpen(tester, skipBack);
    await finger.slideTo(tester, 15);

    await tickTo(tester, app, seconds(10));
    expect(isSkipEnabled(tester, skipBack), isTrue);
    await finger.lift(tester);

    expect(timerState(tester, app), [
      seconds(10),
      true,
      ['15', '5'],
    ]);
  });

  testWidgets('#526 AC-31: screen readers hear the same picker while an option '
      'is marked', (tester) async {
    final semantics = tester.ensureSemantics();
    await startSkippingAt(tester, seconds(90));
    final finger = await holdOpen(tester, skipBack);
    String heard() => tester.getSemantics(stepPicker).toStringDeep();
    final unmarked = heard();

    for (final step in stepsInOrder) {
      await finger.slideTo(tester, step);
      expectMarked(tester, step);
      expect(heard(), unmarked);
    }
    semantics.dispose();
  });
}
