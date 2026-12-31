import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/motion/fade_rise_transition.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';

import '../../fakes/scare_at.dart';
import 'timer_phase_motion_harness.dart';

Color? _colorOf(WidgetTester tester, String countdown) => tester
    .widget<AnimatedDefaultTextStyle>(
      find
          .ancestor(
            of: find.text(countdown),
            matching: find.byType(AnimatedDefaultTextStyle),
          )
          .first,
    )
    .style
    .color;

void main() {
  testWidgets('AC-22: the countdown digits change in the frame of the tick, '
      'across the 10 s boundary', (tester) async {
    final app = await startTimer(tester);
    final colors = Theme.of(tester.element(find.byType(TimerRing))).colorScheme;

    for (final (elapsed, shown, imminent) in [
      (const Duration(milliseconds: 49999), '00:11', false),
      (seconds(50), '00:10', false),
      (seconds(51), '00:09', true),
    ]) {
      app.clock.tickAt(elapsed);
      await tester.pump();
      expect(find.text(shown), findsOneWidget, reason: '$elapsed');
      expect(
        _colorOf(tester, shown),
        imminent ? colors.error : colors.onSurface,
        reason: '$elapsed',
      );
    }
  });

  testWidgets('AC-22: the ring and countdown are never inside a fade', (
    tester,
  ) async {
    final app = await startTimer(tester);
    app.clock.tickAt(seconds(30));
    await tester.pump();

    final ring = find.byType(TimerRing);
    expect(
      find.ancestor(of: ring, matching: find.byType(FadeRiseTransition)),
      findsNothing,
    );
    expect(
      find.ancestor(
        of: find.text('00:30'),
        matching: find.byType(FadeRiseTransition),
      ),
      findsNothing,
    );
    expect(tester.widget<TimerRing>(ring).progress, 30 / 200);
  });
}
