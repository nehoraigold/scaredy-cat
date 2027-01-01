import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring_painter.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import 'component_harness.dart';

const _center = Offset(175, 175);
final _circle = Rect.fromCircle(center: _center, radius: 163);

final _painted = find.descendant(
  of: find.byType(TimerRing),
  matching: find.byType(CustomPaint),
);

Future<void> _pumpRing(
  WidgetTester tester,
  double progress, {
  bool isImminent = false,
  double dimension = 350,
}) => pumpComponent(
  tester,
  SizedBox.square(
    dimension: dimension,
    child: TimerRing(
      progress: progress,
      isImminent: isImminent,
      semanticsValue: '',
      child: const SizedBox.expand(),
    ),
  ),
);

PaintPattern _track({double scale = 1}) => paints
  ..circle(
    x: 175 * scale,
    y: 175 * scale,
    radius: 163 * scale,
    strokeWidth: 12 * scale,
    style: PaintingStyle.stroke,
    color: AppLook.standard.timer.track,
  );

PaintPattern _arc(double progress) => _track()
  ..save()
  ..translate(x: 175, y: 175)
  ..rotate(angle: -pi / 2)
  ..translate(x: -175, y: -175)
  ..arc(
    rect: _circle,
    startAngle: 0,
    sweepAngle: 2 * pi * progress,
    strokeWidth: 12,
    strokeCap: StrokeCap.round,
    style: PaintingStyle.stroke,
  )
  ..restore();

void main() {
  testWidgets('AC-1: the track is a 163 circle with a 12 stroke', (
    tester,
  ) async {
    await _pumpRing(tester, 0.325);

    expect(_painted, _track());
  });

  testWidgets('AC-2, AC-6: the arc runs clockwise from 12 o\'clock with '
      'round caps, in a canvas turned -90°', (tester) async {
    await _pumpRing(tester, 0.325);

    expect(_painted, _arc(0.325));
  });

  testWidgets('AC-3: at 0 there is no arc, only the track and the dot', (
    tester,
  ) async {
    await _pumpRing(tester, 0);

    expect(_painted, paintsExactlyCountTimes(#drawArc, 0));
    expect(_painted, paintsExactlyCountTimes(#drawCircle, 2));
    expect(_painted, _track()..circle(x: 175, y: 12, radius: 10));
  });

  test('AC-4: the dot sits on the circle at the mockups\' points', () {
    for (final (progress, x, y) in [
      (0.0, 175.0, 12.0),
      (0.325, 320.2, 249.0),
      (0.33, 317.8, 253.5),
      (1.0, 175.0, 12.0),
    ]) {
      final dot = TimerRingPainter(
        progress: progress,
        isImminent: false,
        look: AppLook.standard,
      ).dotCenter(_circle);
      expect(dot.dx, closeTo(x, 0.1), reason: '$progress');
      expect(dot.dy, closeTo(y, 0.1), reason: '$progress');
    }
  });

  testWidgets('AC-4, AC-5: the dot is r 10, orange, lilac when imminent', (
    tester,
  ) async {
    await _pumpRing(tester, 0.325);
    expect(
      _painted,
      _arc(0.325)..circle(radius: 10, color: AppLook.standard.timer.dot),
    );

    await _pumpRing(tester, 0.325, isImminent: true);
    expect(
      _painted,
      _arc(0.325)
        ..circle(radius: 10, color: AppLook.standard.timer.dotImminent),
    );
    expect(AppLook.standard.timer.dot, const Color(0xFFFFC857));
    expect(AppLook.standard.timer.dotImminent, const Color(0xFFD4B5F7));
    expect(AppLook.standard.timer.track, const Color(0xFF2A1D3B));
  });

  test('AC-6: the arc gradient runs #9D51FA to #7C32EF, top-left to '
      'bottom-right of the turned canvas', () {
    final gradient = AppLook.standard.gradients.timerRing as LinearGradient;

    expect(gradient.colors, const [Color(0xFF9D51FA), Color(0xFF7C32EF)]);
    expect(gradient.begin, Alignment.topLeft);
    expect(gradient.end, Alignment.bottomRight);
  });

  testWidgets('AC-7: progress outside 0 to 1 is clamped', (tester) async {
    await _pumpRing(tester, -0.1);
    expect(_painted, paintsExactlyCountTimes(#drawArc, 0));

    await _pumpRing(tester, 1.2);
    expect(_painted, _arc(1));
    expect(tester.takeException(), isNull);
  });

  test('AC-8: it repaints only when progress or imminence changes', () {
    TimerRingPainter ring(double progress, {bool isImminent = false}) =>
        TimerRingPainter(
          progress: progress,
          isImminent: isImminent,
          look: AppLook.standard,
        );

    expect(ring(0.5).shouldRepaint(ring(0.5)), isFalse);
    expect(ring(0.5).shouldRepaint(ring(0.6)), isTrue);
    expect(ring(0.5).shouldRepaint(ring(0.5, isImminent: true)), isTrue);
  });

  testWidgets('AC-9: at 175 the ring, stroke, dot and readout halve', (
    tester,
  ) async {
    await _pumpRing(tester, 0, dimension: 175);

    expect(_painted, _track(scale: 0.5)..circle(x: 87.5, y: 6, radius: 5));
    final readout = find.descendant(
      of: find.byType(TimerRing),
      matching: find.byType(SizedBox),
    );
    expect(tester.getSize(readout.last), const Size(135, 80));
  });
}
