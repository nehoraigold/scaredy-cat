import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/formatting/walkthrough/walkthrough_words.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/warning_step.dart';

import '../navigation/now_playing_harness.dart' show playThenLeave;
import 'walkthrough_harness.dart';

const _iOS = TargetPlatformVariant({TargetPlatform.iOS});

const _laterSteps = [WalkthroughStep.sync, WalkthroughStep.spoilerFree];

/// Swipes from the left edge past halfway, too slowly to count as a fling.
Future<void> _swipeBack(WidgetTester tester) async {
  await tester.timedDragFrom(
    const Offset(5, 300),
    Offset(tester.getSize(walkthrough).width * 0.6, 0),
    const Duration(seconds: 1),
  );
  await tester.pumpAndSettle();
}

Finder _title(WalkthroughStep step) =>
    inWalkthrough(find.text(WalkthroughWords.title(step)));

void main() {
  testWidgets('#547 AC-2: How it works opens step 1, with no Back button and '
      'no now-playing bar, even while a movie plays', (tester) async {
    await playThenLeave(tester);

    await openWalkthrough(tester);

    expectStep(WalkthroughStep.warning);
    expect(headerBack, findsNothing);
    expect(find.byType(NowPlayingBar), findsNothing);
  });

  testWidgets('#547 AC-3: each of three more visits starts at step 1, untried, '
      'and closing returns to the Settings tab', (tester) async {
    await pumpWalkthrough(tester);

    for (var visit = 0; visit < 3; visit++) {
      await tapAndSettle(tester, tryButton);
      await goOnTo(tester, WalkthroughStep.spoilerFree);
      await tapAndSettle(tester, doneButton);
      expectBackOnSettings();

      await tapAndSettle(tester, howItWorksRow);
      expectStep(WalkthroughStep.warning);
      expect(find.text(WarningStep.untried.text), findsOneWidget);
      expect(find.text(WarningStep.tried.text), findsNothing);
    }
  });

  for (final step in [WalkthroughStep.warning, WalkthroughStep.sync]) {
    testWidgets('#547 AC-4: Skip on step ${step.index + 1} closes it', (
      tester,
    ) async {
      await pumpWalkthrough(tester, step: step);

      await tapAndSettle(tester, skipButton);

      expectBackOnSettings();
    });
  }

  testWidgets('#547 AC-5: Done on step 3 closes it', (tester) async {
    await pumpWalkthrough(tester, step: WalkthroughStep.spoilerFree);

    await tapAndSettle(tester, doneButton);

    expectBackOnSettings();
  });

  testWidgets('#547 AC-6: system Back goes back a step at a time, then '
      'closes', (tester) async {
    final app = await pumpWalkthrough(
      tester,
      step: WalkthroughStep.spoilerFree,
    );

    await app.systemBack(tester);
    expectStep(WalkthroughStep.sync);
    await app.systemBack(tester);
    expectStep(WalkthroughStep.warning);
    await app.systemBack(tester);
    expectBackOnSettings();
  });

  for (final step in _laterSteps) {
    testWidgets('#547 AC-7: the header Back on step ${step.index + 1} shows '
        'the previous step', (tester) async {
      await pumpWalkthrough(tester, step: step);

      await tapAndSettle(tester, headerBack);

      expectStep(step.previous!);
    });

    testWidgets('#547 AC-9: on iOS the edge swipe leaves step '
        '${step.index + 1} in place, and closes step 1 after Back', (
      tester,
    ) async {
      await pumpWalkthrough(tester, step: step);

      await _swipeBack(tester);
      expectStep(step);
      expect(tester.getTopLeft(walkthrough), Offset.zero);

      await goBackToStart(tester, from: step);
      await _swipeBack(tester);
      expectBackOnSettings();
    }, variant: _iOS);
  }

  testWidgets('#547 AC-8: on iOS the edge swipe closes step 1', (tester) async {
    await pumpWalkthrough(tester);

    await _swipeBack(tester);

    expectBackOnSettings();
  }, variant: _iOS);

  testWidgets('#547 AC-13: Next and Back cut to the other step', (
    tester,
  ) async {
    await pumpWalkthrough(tester);

    await tester.tap(nextButton);
    await tester.pump();
    expect(_title(WalkthroughStep.warning), findsNothing);
    expect(_title(WalkthroughStep.sync).hitTestable(), findsOneWidget);

    await tester.tap(headerBack);
    await tester.pump();
    expect(_title(WalkthroughStep.sync), findsNothing);
    expect(_title(WalkthroughStep.warning).hitTestable(), findsOneWidget);
  });
}
