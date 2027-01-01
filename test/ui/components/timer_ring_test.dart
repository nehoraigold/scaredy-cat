import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring_painter.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/ellipse_gradient_transform.dart';

import 'component_harness.dart';

Future<void> _pumpRing(WidgetTester tester, double progress) => pumpComponent(
  tester,
  SizedBox.square(
    dimension: 350,
    child: TimerRing(
      progress: progress,
      isImminent: false,
      semanticsValue: '33%, 2 jump scares ahead',
      child: const Text('readout'),
    ),
  ),
);

Offset _mapped(Matrix4 matrix, Offset point) =>
    MatrixUtils.transformPoint(matrix, point);

void main() {
  testWidgets('AC-10: one node says Movie progress and the value it is '
      'given', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpRing(tester, 0.325);

    final ring = find.bySemanticsLabel(TimerRing.semanticsLabel);
    expect(ring, findsOneWidget);
    expect(
      tester.getSemantics(ring),
      isSemantics(label: 'Movie progress', value: '33%, 2 jump scares ahead'),
    );
    expect(find.bySemanticsLabel('readout'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('AC-11: the readout box is 270×160, centered in the ring', (
    tester,
  ) async {
    await _pumpRing(tester, 0.5);

    final ring = tester.getRect(find.byType(TimerRing));
    final readout = tester.getRect(
      find
          .ancestor(of: find.text('readout'), matching: find.byType(SizedBox))
          .first,
    );
    expect(readout.size, const Size(270, 160));
    expect(readout.center, ring.center);
  });

  for (final side in [240.0, 350.0]) {
    testWidgets('#460: on a ring of $side what is above the readout keeps '
        'its size, xs over the readout box, which stays in place', (
      tester,
    ) async {
      const above = SizedBox(key: Key('above'), width: 112, height: 32);
      final readouts = <Rect>{};
      for (final aboveReadout in [null, above]) {
        await pumpComponent(
          tester,
          SizedBox.square(
            dimension: side,
            child: TimerRing(
              progress: 0.5,
              isImminent: false,
              semanticsValue: '50%',
              aboveReadout: aboveReadout,
              child: const SizedBox.expand(key: Key('readout')),
            ),
          ),
        );
        readouts.add(tester.getRect(find.byKey(const Key('readout'))));
      }

      final rect = tester.getRect(find.byKey(const Key('above')));
      expect(readouts, hasLength(1));
      expect(rect.size, const Size(112, 32));
      expect(rect.center.dx, moreOrLessEquals(readouts.single.center.dx));
      expect(readouts.single.top - rect.bottom, moreOrLessEquals(4));
    });
  }

  testWidgets('AC-43, AC-44: with no marks given the ring draws none, and '
      'nothing on it animates but the halo', (tester) async {
    await _pumpRing(tester, 0.5);
    final painted = find.descendant(
      of: find.byType(TimerRing),
      matching: find.byType(CustomPaint),
    );

    expect(painted, paintsExactlyCountTimes(#drawArc, 1));
    expect(painted, paintsExactlyCountTimes(#drawCircle, 2));
    expect(painted, paintsExactlyCountTimes(#drawLine, 0));
    expect(
      find.descendant(
        of: find.byType(TimerRing),
        matching: find.byWidgetPredicate(
          (widget) => widget is ImplicitlyAnimatedWidget,
        ),
      ),
      findsOneWidget,
    );
    await _pumpRing(tester, 0.8);
    final ring = tester.widget<CustomPaint>(painted).painter!;
    expect((ring as TimerRingPainter).progress, 0.8);
    expect(tester.hasRunningAnimations, isFalse);
    expect(painted, paintsExactlyCountTimes(#drawArc, 1));
  });

  test('AC-29: the ellipse is 110% wide and 40% tall, from the top', () {
    const transform = EllipseGradientTransform(Alignment.topCenter, 1.1, 0.4);
    const bounds = Rect.fromLTWH(0, 0, 390, 844);

    final matrix = transform.transform(bounds);

    expect(_mapped(matrix, const Offset(195, 0)), const Offset(195, 0));
    final edgeX = _mapped(matrix, const Offset(195 + 390, 0));
    expect(edgeX.dx, closeTo(195 + 1.1 * 390, 0.001));
    final edgeY = _mapped(matrix, const Offset(195, 390));
    expect(edgeY.dy, closeTo(0.4 * 844, 0.001));
  });

  test('AC-29: a square box scales by the factors only', () {
    const transform = EllipseGradientTransform(Alignment.center, 2, 0.5);
    const bounds = Rect.fromLTWH(0, 0, 100, 100);

    final matrix = transform.transform(bounds);

    expect(_mapped(matrix, const Offset(100, 100)), const Offset(150, 75));
  });

  test('AC-30: the timer background is the radial #180B2C to #08060C', () {
    final background =
        AppLook.standard.gradients.timerBackground as RadialGradient;

    expect(background.center, Alignment.topCenter);
    expect(background.radius, 1);
    expect(background.colors, const [Color(0xFF180B2C), Color(0xFF08060C)]);
    expect(background.stops, const [0.0, 1.0]);
    expect(
      background.transform,
      isA<EllipseGradientTransform>()
          .having((t) => t.widthFactor, 'width', 1.1)
          .having((t) => t.heightFactor, 'height', 0.4),
    );
  });

  test('AC-36: pause is two filled 4.4×14 bars in a 24 view box', () {
    final path = AppGlyph.pause.path;

    expect(AppGlyph.pause.strokeWidth, isNull);
    expect(AppGlyph.pause.viewBox, const Size.square(24));
    expect(path.getBounds(), const Rect.fromLTRB(6, 5, 18, 19));
    expect(path.contains(const Offset(8.2, 12)), isTrue);
    expect(path.contains(const Offset(15.8, 12)), isTrue);
    expect(path.contains(const Offset(12, 12)), isFalse);
    expect(path.contains(const Offset(6.1, 5.1)), isFalse, reason: 'r 1.6');
  });

  test('AC-36: checkCircle is a r 9 circle and a check, stroked at 1.8', () {
    final path = AppGlyph.checkCircle.path;

    expect(AppGlyph.checkCircle.strokeWidth, 1.8);
    expect(path.getBounds(), const Rect.fromLTRB(3, 3, 21, 21));
    final contours = path.computeMetrics().toList();
    expect(contours, hasLength(2));
    final check = contours.last;
    final start = check.getTangentForOffset(0)!.position;
    final end = check.getTangentForOffset(check.length)!.position;
    expect((start - const Offset(8, 12.3)).distance, lessThan(0.001));
    expect((end - const Offset(16, 9.6)).distance, lessThan(0.001));
  });
}
