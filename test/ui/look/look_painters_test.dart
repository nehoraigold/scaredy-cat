import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_progress_ring.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring_painter.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import 'look_switch_app.dart';
import 'made_up_palette.dart';

TimerRingPainter _timerRing(AppLook look) =>
    TimerRingPainter(progress: 0.5, isImminent: false, look: look);

CustomPainter _nowPlayingRing(WidgetTester tester) => tester
    .widget<CustomPaint>(
      find.descendant(
        of: find.byType(NowPlayingProgressRing),
        matching: find.byType(CustomPaint),
      ),
    )
    .painter!;

void main() {
  test('#541 AC-10: the timer ring repaints when only the look differs', () {
    final ring = _timerRing(AppLook.standard);

    expect(_timerRing(madeUpLook).shouldRepaint(ring), isTrue);
    expect(_timerRing(AppLook.standard).shouldRepaint(ring), isFalse);
  });

  testWidgets('#541 AC-10: the now-playing ring repaints when only the look '
      'differs', (tester) async {
    final look = ValueNotifier(AppLook.standard);
    addTearDown(look.dispose);
    Future<CustomPainter> pumpedRing({double progress = 0.5}) async {
      await tester.pumpWidget(
        LookSwitch(
          look: look,
          child: NowPlayingProgressRing(progress: progress),
        ),
      );
      return _nowPlayingRing(tester);
    }

    final ring = await pumpedRing();
    expect((await pumpedRing()).shouldRepaint(ring), isFalse);

    look.value = madeUpLook;
    expect((await pumpedRing()).shouldRepaint(ring), isTrue);
  });
}
