import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/timer/ring_geometry.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring_painter.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'component_harness.dart';

final _painted = find.descendant(
  of: find.byType(TimerRing),
  matching: find.byType(CustomPaint),
);

Future<void> _pumpRing(
  WidgetTester tester, {
  bool canDrag = true,
  bool isHeld = false,
  double dimension = 350,
}) => pumpComponent(
  tester,
  SizedBox.square(
    dimension: dimension,
    child: TimerRing(
      progress: 0,
      isImminent: false,
      semanticsValue: '',
      canDrag: canDrag,
      isHeld: isHeld,
      child: const SizedBox.expand(),
    ),
  ),
);

double _haloOpacity(WidgetTester tester) =>
    (tester.widget<CustomPaint>(_painted).painter! as TimerRingPainter)
        .haloOpacity;

void main() {
  testWidgets('#404: a dot that can be dragged is a larger knob with a white '
      'rim, with no halo at rest', (tester) async {
    await _pumpRing(tester);

    expect(_painted, paintsExactlyCountTimes(#drawCircle, 3));
    expect(
      _painted,
      paints
        ..circle(radius: 163)
        ..circle(x: 175, y: 12, radius: 14, color: AppLook.standard.timer.dot)
        ..circle(
          x: 175,
          y: 12,
          radius: 14,
          color: AppLook.standard.timer.knobRim,
          strokeWidth: 3,
          style: PaintingStyle.stroke,
        ),
    );
  });

  testWidgets('#404: held, a white 20% halo sits under the knob, and all of '
      'it scales with the ring', (tester) async {
    await _pumpRing(tester, isHeld: true, dimension: 175);

    expect(AppLook.standard.timer.knobHalo, const Color(0x33FFFFFF));
    expect(
      _painted,
      paints
        ..circle(radius: 81.5)
        ..circle(
          x: 87.5,
          y: 6,
          radius: 15,
          color: AppLook.standard.timer.knobHalo,
        )
        ..circle(x: 87.5, y: 6, radius: 7, color: AppLook.standard.timer.dot)
        ..circle(x: 87.5, y: 6, radius: 7, strokeWidth: 1.5),
    );
  });

  testWidgets('#404: the halo fades in and out over quick', (tester) async {
    await _pumpRing(tester);
    for (final (isHeld, settled) in [(true, 1.0), (false, 0.0)]) {
      await _pumpRing(tester, isHeld: isHeld);
      await tester.pump(AppMotion.quick ~/ 2);
      expect(_haloOpacity(tester), closeTo(0.5, 0.01));
      await tester.pump(AppMotion.quick ~/ 2);
      expect(_haloOpacity(tester), settled);
    }
  });

  testWidgets('#404: a dot that can\'t be dragged never gets a halo', (
    tester,
  ) async {
    await _pumpRing(tester, canDrag: false, isHeld: true);

    expect(_painted, paintsExactlyCountTimes(#drawCircle, 2));
  });

  test('#404: it repaints when the knob or its halo changes', () {
    TimerRingPainter ring({
      RingGeometry geometry = RingGeometry.timerWithKnob,
      double haloOpacity = 0,
    }) => TimerRingPainter(
      progress: 0.5,
      isImminent: false,
      look: AppLook.standard,
      geometry: geometry,
      haloOpacity: haloOpacity,
    );

    expect(ring().shouldRepaint(ring()), isFalse);
    expect(ring().shouldRepaint(ring(haloOpacity: 0.5)), isTrue);
    expect(ring().shouldRepaint(ring(geometry: RingGeometry.timer)), isTrue);
  });
}
