import 'package:flutter_test/flutter_test.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../timer_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'step_picker_press_harness.dart';
import 'step_picker_slide_harness.dart';

void main() {
  testWidgets('#533 AC-30: a warning fires once under a pressed option, which '
      'is still picked', (tester) async {
    final app = await startSkippingAt(tester, seconds(50));
    await openPicker(tester, app, skipBack);
    final finger = await pressOption(tester, 15);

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

  testWidgets('#533 AC-31: picking while paused exactly on a scare neither '
      'moves the timer nor warns', (tester) async {
    final app = await startSkippingAt(tester, seconds(56));
    await playOn(tester, app, 60);
    await tapPlaybackControl(tester);
    final warned = warnings(app);
    await openPicker(tester, app, skipBack);

    final finger = await pressOption(tester, 15);
    await finger.slideTo(tester, 30);
    await finger.lift(tester);

    expect(stepPicker, findsNothing);
    expect(warnings(app), warned);
    expect(timerState(tester, app), [
      seconds(60),
      false,
      ['30', '5'],
    ]);
  });

  testWidgets("#533 AC-32: at 0:00 a press in the disabled back arrow's "
      'picker still picks', (tester) async {
    final app = await startSkippingAt(tester, Duration.zero);
    expect(isSkipEnabled(tester, skipBack), isFalse);
    await openPicker(tester, app, skipBack);

    final finger = await pressOption(tester, 15);
    await finger.slideTo(tester, 30);
    await finger.lift(tester);

    expect(timerState(tester, app), [
      Duration.zero,
      true,
      ['30', '5'],
    ]);
  });

  testWidgets('#533 AC-32: a forward arrow that turns off under a pressed '
      'option is still set', (tester) async {
    final app = await startSkippingAt(tester, seconds(115), movie: noRuntime);
    await openPicker(tester, app, skipForward);
    final finger = await pressOption(tester, 15);

    await playOn(tester, app, 120);
    expect(isSkipEnabled(tester, skipForward), isFalse);
    await finger.slideTo(tester, 30);
    await finger.lift(tester);

    expect(stepPicker, findsNothing);
    expect(app.clock.elapsed, seconds(120));
    expect(skipNumbers(tester), ['5', '30']);
  });
}
