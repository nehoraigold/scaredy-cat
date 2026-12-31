import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../drawn_text.dart';
import '../record_platform_messages.dart';
import 'compact_timer_harness.dart';
import 'movie_timer_harness.dart';
import 'next_scare_harness.dart';
import 'timer_fade_harness.dart';

/// More than one line of the wide test font.
const _longTitle = 'The Texas Chainsaw Massacre';

// The cases that depend on what fits are in test/ui/golden/compact_timer_*,
// for the real fonts.
void main() {
  testWidgets('#476 AC-7: at 2x the fade and the scroll follow the next '
      'scare, and the ring goes back to its place', (tester) async {
    final app = await showCompactTimer(
      tester,
      textScale: 2,
      movie: movieOfScares([
        (30, sixLines, JumpScareType.minor),
        (60, '', JumpScareType.major),
        (90, sixLines, JumpScareType.minor),
      ]),
    );
    final ring = ringRect(tester);
    await scrollDial(tester, toEnd: true);
    expect(topBlockPosition(tester).pixels, greaterThan(0));

    await tickToSecond(tester, app, 40);
    expectNothingMore(tester);
    expect(topBlockPosition(tester).pixels, 0);
    expect(ringRect(tester), ring);

    await tickToSecond(tester, app, 65);
    expectDialFades(tester);
    expect(ringRect(tester), ring);
  });

  testWidgets('#476 AC-13: at 610 high and 1x a long title still gets 2 '
      'lines', (tester) async {
    await startTimerAt(tester, 10, movie: longestDescribed(title: _longTitle));
    await showOn(tester, const Size(360, 610), textScale: 1);

    expect(lineCount(drawnTitle()), 2);
  });

  testWidgets('#476 AC-15: at 2x each quick tap moves the time by 5 s, with '
      'one haptic and one announcement', (tester) async {
    final app = await showCompactTimer(
      tester,
      textScale: 2,
      movie: movieOfScares([(170, doorSlams, JumpScareType.minor)]),
      second: 60,
    );
    final announced = recordAnnouncements(tester);

    for (final (index, (arrow, elapsed)) in [
      (skipBack, 55),
      (skipBack, 50),
      (skipForward, 55),
      (skipForward, 60),
    ].indexed) {
      await tester.tap(arrow);
      expect(app.clock.elapsed, seconds(elapsed));
      expect(app.tapFeedback.tapCount, index + 1);
      expect(announced, hasLength(index + 1));
    }
    expect(announced, [
      'Moved to 0:00:55',
      'Moved to 0:00:50',
      'Moved to 0:00:55',
      'Moved to 0:01:00',
    ]);
    await tester.pumpAndSettle();
  });

  testWidgets('#476 AC-15: at 2x screen readers hear the arrows in order, and '
      'back does nothing at 0:00:00', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await showCompactTimer(tester, textScale: 2, second: 0);
    final announced = recordAnnouncements(tester);

    expect([
      for (final node in tester.semantics.simulatedAccessibilityTraversal())
        if (skipLabels.contains(node.label)) node.label,
    ], skipLabels);
    expect(skipStates(tester), [false, true]);

    await tester.tap(skipBack);
    await tester.pumpAndSettle();
    expect(app.clock.elapsed, Duration.zero);
    expect(app.tapFeedback.tapCount, 0);
    expect(announced, isEmpty);
    semantics.dispose();
  });

  testWidgets('#476 AC-17: the ring follows a change of text size or height, '
      'never closer than 16 to the header, and the time stays', (tester) async {
    final app = await showCompactTimer(tester, textScale: 2);
    final rings = <(double, double), Rect>{};

    for (final (height, textScale) in [
      (640.0, 1.0),
      (640.0, 2.0),
      (712.0, 2.0),
      (640.0, 1.0),
      (640.0, 2.0),
    ]) {
      useSurface(tester, Size(360, height), textScale: textScale);
      await tester.pump();

      final reason = '$height at ${textScale}x';
      expect(tester.takeException(), isNull, reason: reason);
      final ring = ringRect(tester);
      expect(
        rings.putIfAbsent((height, textScale), () => ring),
        ring,
        reason: reason,
      );
      expect(
        gapAboveRing(tester),
        greaterThanOrEqualTo(AppSpacing.md),
        reason: reason,
      );
      expect(find.text('Elapsed 0:00:10'), findsOneWidget);
      expect(app.clock.elapsed, seconds(10));
      expect(app.clock.isRunning, isTrue);
    }
    expect(rings.values.toSet(), hasLength(3));
  });
}
