import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/guide_row.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/step_progress.dart';
import 'package:scaredy_cat/ui/settings/spoiler_free_row.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../find_glyph.dart';
import '../find_logo.dart';
import 'movie_page_harness.dart' show textsIn;
import 'walkthrough_harness.dart';

/// Whether each progress capsule is filled, from the start.
List<bool> _filled(WidgetTester tester) => [
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(
      of: find.byType(StepProgress),
      matching: find.byType(DecoratedBox),
    ),
  ))
    (box.decoration as BoxDecoration).color ==
        AppLook.standard.colorScheme.secondary,
];

void main() {
  testWidgets('#547 AC-10: step 1 shows its words, the cat, Try a warning, '
      'Next and Skip, with one capsule filled', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpWalkthrough(tester);

    expect(textsIn(tester, walkthrough), [
      'Brace for every scare',
      'Your phone buzzes when a jump scare is coming.',
      "Try it now, so you'll know it in the dark.",
      'Try a warning',
      'Next',
      'Skip',
    ]);
    expect(
      inWalkthrough(findLogo(LogoExpression.normal, size: AppSizes.logoStatus)),
      findsOneWidget,
    );
    expect(inWalkthrough(findGlyph(AppGlyph.vibrate)), findsOneWidget);
    expect(find.semantics.byLabel('Step 1 of 3'), findsOne);
    expect(_filled(tester), [true, false, false]);
    semantics.dispose();
  });

  testWidgets('#547 AC-11: step 2 shows its words and three rows, in order, '
      'that take no taps, with two capsules filled', (tester) async {
    final app = await pumpWalkthrough(tester, step: WalkthroughStep.sync);

    expect(textsIn(tester, walkthrough), [
      'Keep time with the movie',
      'Warnings follow the timer.',
      'Pick your movie',
      'Browse or search the list.',
      'Start together',
      'Tap Watch Movie as it begins. Pause when you pause it.',
      'Out of sync?',
      "Tap the arrows, or hold the ring's dot and drag it.",
      'Next',
      'Skip',
    ]);
    final rows = tester.widgetList<GuideRow>(find.byType(GuideRow)).toList();
    expect(rows.map((row) => row.glyph), [
      AppGlyph.movies,
      AppGlyph.play,
      AppGlyph.skipForward,
    ]);
    expect(_filled(tester), [true, true, false]);

    for (final row in rows) {
      await tester.tapAt(tester.getCenter(find.byWidget(row)));
      await tester.pumpAndSettle();
    }
    expectStep(WalkthroughStep.sync);
    expect(app.tapFeedback.tapCount, 0);
    expect(app.hapticDevice.vibrations, 0);
  });

  testWidgets('#547 AC-12: step 3 shows its words, the Spoiler-free switch, '
      'the hint and Done, with no Skip and every capsule filled', (
    tester,
  ) async {
    await pumpWalkthrough(tester, step: WalkthroughStep.spoilerFree);

    expect(textsIn(tester, walkthrough), [
      'You choose what you see',
      'Warnings are the same either way.',
      SpoilerFreeRow.title,
      SpoilerFreeRow.helpText,
      'Change it any time in Settings › General.',
      'Done',
      // Hidden: it only keeps its space.
      'Skip',
    ]);
    expect(inWalkthrough(find.byType(SettingsSwitch)), findsOneWidget);
    expect(skipButton.hitTestable(), findsNothing);
    expect(_filled(tester), [true, true, true]);
  });
}
