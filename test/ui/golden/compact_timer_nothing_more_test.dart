import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

import '../screens/compact_timer_harness.dart';
import '../screens/next_scare_harness.dart';
import '../screens/timer_fade_harness.dart';
import 'golden_scare_description.dart';

// Lives here for this folder's real fonts, which decide what fits.
void main() {
  for (final textScale in [1.3, 2.0]) {
    testWidgets('#476 AC-5: at ${textScale}x with spoiler-free on, nothing '
        'suggests a description, not even to screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      await showCompactTimer(tester, textScale: textScale, spoilerFree: true);

      expectNothingMore(tester);
      expect(
        find.semantics.byLabel(
          RegExp(RegExp.escape(longestBundledDescription)),
        ),
        findsNothing,
      );
      semantics.dispose();
    });

    for (final blank in ['', '  \n']) {
      testWidgets('#476 AC-5: at ${textScale}x the blank description '
          '"${blank.replaceAll('\n', r'\n')}" leaves nothing to see', (
        tester,
      ) async {
        await showCompactTimer(
          tester,
          textScale: textScale,
          movie: movieOfScares([(30, blank, JumpScareType.major)]),
        );

        expectNothingMore(tester);
      });
    }

    testWidgets('#476 AC-5: at ${textScale}x "No more warnings" leaves '
        'nothing to see', (tester) async {
      await showCompactTimer(tester, textScale: textScale, second: 40);

      expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
      expectNothingMore(tester);
    });
  }

  testWidgets('#476 AC-6: at 2x a one-word description shows in full, with '
      'no fade', (tester) async {
    await showCompactTimer(
      tester,
      textScale: 2,
      movie: movieOfScares([
        (30, 'Scream', JumpScareType.major),
      ], title: compactTitle),
    );

    expect(find.text('Scream'), findsOneWidget);
    expectDialFits(tester);
  });
}
