import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/adjust_time_row.dart';

import '../../fakes/scare_at.dart';
import '../components/adjust_time_row_finders.dart';
import '../record_platform_messages.dart';
import 'compact_timer_harness.dart';
import 'movie_timer_harness.dart';
import 'next_scare_harness.dart';
import 'timer_fade_harness.dart';

const _spoken = [
  'Back 30 seconds',
  'Back 15 seconds',
  'Forward 15 seconds',
  'Forward 30 seconds',
];

/// More than one line of the wide test font.
const _longTitle = 'The Texas Chainsaw Massacre';

int _titleLines(WidgetTester tester) {
  final title = tester.renderObject<RenderParagraph>(find.text(_longTitle));
  final boxes = title.getBoxesForSelection(
    const TextSelection(baseOffset: 0, extentOffset: _longTitle.length),
  );
  return {for (final box in boxes) box.top}.length;
}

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

  for (final textScale in [1.3, 2.0]) {
    for (final hasBars in [false, true]) {
      testWidgets('#476 AC-12: at ${textScale}x, bars $hasBars, the buttons '
          'are in one row under 624 inside the safe areas', (tester) async {
        await startTimerAt(tester, 10);
        if (hasBars) fakeSystemBars(tester);

        for (final (safeHeight, rows) in [(623.0, 1), (624.0, 2)]) {
          final height = hasBars ? safeHeight + 72 : safeHeight;
          await showOn(tester, Size(360, height), textScale: textScale);
          expect(adjustRowCount(tester), rows, reason: '$safeHeight');
          expect(tester.takeException(), isNull);
        }
      });
    }
  }

  testWidgets('#476 AC-13: at 610 high and 1x the buttons are in one row and '
      'a long title still gets 2 lines', (tester) async {
    await startTimerAt(tester, 10, movie: longestDescribed(title: _longTitle));
    await showOn(tester, const Size(360, 610), textScale: 1);

    expect(adjustRowCount(tester), 1);
    expect(_titleLines(tester), 2);
  });

  testWidgets('#476 AC-15: in one row at 2x, each quick tap moves the time by '
      'its own offset, with one haptic and one announcement', (tester) async {
    final app = await showCompactTimer(
      tester,
      textScale: 2,
      movie: movieOfScares([(170, doorSlams, JumpScareType.minor)]),
      second: 60,
    );
    final announced = recordAnnouncements(tester);

    for (final (index, elapsed) in [30, 15, 30, 60].indexed) {
      await tester.tap(find.text(adjustLabels[index]));
      expect(app.clock.elapsed, seconds(elapsed));
      expect(app.tapFeedback.tapCount, index + 1);
      expect(announced, hasLength(index + 1));
      expect(announced.last, AdjustTimeRow.movedTo(seconds(elapsed)));
    }
    await tester.pumpAndSettle();
  });

  testWidgets('#476 AC-15: in one row at 2x, screen readers hear the buttons '
      'in order, and minus does nothing at 0:00:00', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await showCompactTimer(tester, textScale: 2, second: 0);
    final announced = recordAnnouncements(tester);

    expect([
      for (final node in tester.semantics.simulatedAccessibilityTraversal())
        if (_spoken.contains(node.label)) node.label,
    ], _spoken);
    expect(
      [for (final label in adjustLabels) isAdjustEnabled(tester, label)],
      [false, false, true, true],
    );

    await tester.tap(find.text(adjustLabels[0]));
    await tester.tap(find.text(adjustLabels[1]));
    await tester.pumpAndSettle();
    expect(app.clock.elapsed, Duration.zero);
    expect(app.tapFeedback.tapCount, 0);
    expect(announced, isEmpty);
    semantics.dispose();
  });

  testWidgets('#476 AC-17: the rows and the gap follow a change of text size '
      'or height, and the time stays', (tester) async {
    final app = await showCompactTimer(tester, textScale: 2);

    for (final (height, textScale, rows, gap) in [
      (640.0, 1.0, 1, 16),
      (640.0, 2.0, 1, 8),
      (712.0, 2.0, 2, 16),
      (695.0, 2.0, 1, 16),
      (696.0, 2.0, 2, 16),
      (640.0, 2.0, 1, 8),
    ]) {
      useSurface(tester, Size(360, height), textScale: textScale);
      await tester.pump();

      final reason = '$height at ${textScale}x';
      expect(tester.takeException(), isNull, reason: reason);
      expect(adjustRowCount(tester), rows, reason: reason);
      expect(gapAboveRing(tester), closeTo(gap, 0.5), reason: reason);
      expect(find.text('Elapsed 0:00:10'), findsOneWidget);
      expect(app.clock.elapsed, seconds(10));
      expect(app.clock.isRunning, isTrue);
    }
  });
}
