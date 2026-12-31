import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/timer/ring_geometry.dart';
import 'package:scaredy_cat/ui/components/timer/timer_dot_drag.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'component_harness.dart';

const _ring = Rect.fromLTWH(0, 0, 200, 200);
const _progress = 0.5;

void main() {
  testWidgets('#490 AC-1: removing the held dot in place cancels the grab', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpComponent(tester, _dotDrag(calls));
    await _holdDot(tester);
    // Before the grab, the recognizer cancels by itself when it's removed.
    expect(calls, ['grab']);

    await pumpComponent(tester, const SizedBox.shrink());

    expect(find.byType(TimerDotDrag), findsNothing);
    expect(calls, ['grab', 'cancel']);
  });

  testWidgets('#490 AC-2: a dot removed while held never releases', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpComponent(tester, _dotDrag(calls));
    final finger = await _holdDot(tester);
    await pumpComponent(tester, const SizedBox.shrink());

    await finger.moveBy(const Offset(20, 20));
    await finger.up();
    await tester.pump();

    expect(tester.takeException(), isNull);
    // A late turn is allowed: onTurn may be called when there's no grab.
    expect(calls.where((call) => call != 'turn'), ['grab', 'cancel']);
  });
}

Widget _dotDrag(List<String> calls) => TimerDotDrag(
  ring: _ring,
  progress: _progress,
  onGrab: () => calls.add('grab'),
  onTurn: (_) => calls.add('turn'),
  onRelease: () => calls.add('release'),
  onCancel: () => calls.add('cancel'),
  child: SizedBox.fromSize(size: _ring.size),
);

Future<TestGesture> _holdDot(WidgetTester tester) async {
  final dot = RingGeometry.pointOn(
    RingGeometry.timer.circleIn(_ring),
    _progress,
  );
  final origin = tester.getTopLeft(find.byType(TimerDotDrag));
  final finger = await tester.startGesture(origin + dot);
  await tester.pump(AppMotion.dotHold);
  return finger;
}
