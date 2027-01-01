import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/formatting/walkthrough/walkthrough_words.dart';
import 'package:scaredy_cat/ui/settings/spoiler_free_row.dart';

import '../large_text_phone.dart';
import '../record_platform_messages.dart';
import 'walkthrough_harness.dart';

/// Everything screen readers hear on each step, in order.
const _heard = {
  WalkthroughStep.warning: [
    'Step 1 of 3',
    'Brace for every scare',
    'Your phone buzzes when a jump scare is coming.',
    "Try it now, so you'll know it in the dark.",
    'Try a warning',
    'Next',
    'Skip',
  ],
  WalkthroughStep.sync: [
    'Back',
    'Step 2 of 3',
    'Keep time with the movie',
    'Warnings follow the timer.',
    'Pick your movie\nBrowse or search the list.',
    'Start together\nTap Watch Movie as it begins. Pause when you pause it.',
    "Out of sync?\nTap the arrows, or hold the ring's dot and drag it.",
    'Next',
    'Skip',
  ],
  WalkthroughStep.spoilerFree: [
    'Back',
    'Step 3 of 3',
    'You choose what you see',
    'Warnings are the same either way.',
    '${SpoilerFreeRow.title}\n${SpoilerFreeRow.helpText}',
    'Change it any time in Settings › General.',
    'Done',
  ],
};

List<String> _traversal(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    node.label,
];

void main() {
  testWidgets('#547 AC-32: opening and Try announce no step, and each move '
      'announces its step once', (tester) async {
    final semantics = tester.ensureSemantics();
    final announced = recordAnnouncements(tester);
    final app = await pumpWalkthrough(tester);
    await tapAndSettle(tester, tryButton);
    expect(announced, isEmpty);

    await goOnTo(tester, WalkthroughStep.spoilerFree);
    await tapAndSettle(tester, headerBack);
    await app.systemBack(tester);

    expect(announced, [
      'Step 2 of 3, Keep time with the movie',
      'Step 3 of 3, You choose what you see',
      'Step 2 of 3, Keep time with the movie',
      'Step 1 of 3, Brace for every scare',
    ]);
    semantics.dispose();
  });

  for (final MapEntry(key: step, value: heard) in _heard.entries) {
    testWidgets('#547 AC-33: step ${step.index + 1} reads each part on its '
        'own, in order, with its title as a header', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpWalkthrough(tester, step: step);

      expect(_traversal(tester), heard);
      expect(
        tester.getSemantics(find.text(WalkthroughWords.title(step))),
        isSemantics(label: WalkthroughWords.title(step), isHeader: true),
      );
      semantics.dispose();
    });
  }

  testWidgets('#547 AC-33: step 3 has no Skip for screen readers, and a tap '
      'where it was does nothing', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpWalkthrough(tester, step: WalkthroughStep.sync);
    final skip = tester.getCenter(skipButton);

    await tapAndSettle(tester, nextButton);
    expect(find.semantics.byLabel('Skip'), findsNothing);
    await tester.tapAt(skip);
    await tester.pumpAndSettle();

    expectStep(WalkthroughStep.spoilerFree);
    semantics.dispose();
  });

  for (final isLargeText in [false, true]) {
    testWidgets('#547 AC-34: at ${isLargeText ? 2 : 1}x text every target is '
        'big enough and labeled, and the primary button never moves', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      if (isLargeText) useLargeTextOnPhone(tester);
      await pumpWalkthrough(tester);
      final primary = find.byType(PrimaryActionButton);
      final place = tester.getRect(primary);

      for (final step in WalkthroughStep.values) {
        expectStep(step);
        expect(tester.getRect(primary), place);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        if (step.next != null) await tapAndSettle(tester, nextButton);
      }
      semantics.dispose();
    });
  }
}
