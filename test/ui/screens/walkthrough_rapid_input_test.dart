import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';

import '../app_harness.dart';
import 'settings_screen_harness.dart';
import 'walkthrough_harness.dart';

void main() {
  testWidgets('#547 AC-29: two taps on How it works in one frame open one '
      'walkthrough', (tester) async {
    await AppHarness(const []).pump(tester);
    await tapBarTab(tester, SettingsScreen.heading);

    await doubleTapInOneFrame(tester, howItWorksRow);
    await tapAndSettle(tester, skipButton);

    expectBackOnSettings();
  });

  testWidgets('#547 AC-30: two taps on Next, or on Back, in one frame move one '
      'step', (tester) async {
    await pumpWalkthrough(tester);

    await doubleTapInOneFrame(tester, nextButton);
    expectStep(WalkthroughStep.sync);
    await doubleTapInOneFrame(tester, nextButton);
    expectStep(WalkthroughStep.spoilerFree);
    await doubleTapInOneFrame(tester, headerBack);
    expectStep(WalkthroughStep.sync);
  });

  for (final (name, step, button) in [
    ('Skip', WalkthroughStep.warning, skipButton),
    ('Done', WalkthroughStep.spoilerFree, doneButton),
  ]) {
    testWidgets('#547 AC-31: two taps on $name in one frame close only the '
        'walkthrough', (tester) async {
      await pumpWalkthrough(tester, step: step);

      await doubleTapInOneFrame(tester, button);

      expectBackOnSettings();
      expect(tester.takeException(), isNull);
    });
  }
}
