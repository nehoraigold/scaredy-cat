import 'package:flutter_test/flutter_test.dart';

import '../golden_stage.dart';
import 'motion_recorder.dart';
import 'moving_box.dart';

const _frameShown = Duration(milliseconds: 20);

void _testRecorder(
  String description,
  Future<void> Function(WidgetTester tester) body,
) => testOnGoldenStage(
  description,
  surface: MovingBox.surface,
  body: (tester) async {
    await pumpBox(tester);
    await body(tester);
  },
);

Future<MotionRecorder> _recordTap(
  WidgetTester tester, {
  required int slowdown,
  Duration appTime = MovingBox.duration,
}) async {
  final motion = MotionRecorder(tester, slowdown: slowdown);
  await tester.tap(find.byType(MovingBox));
  await motion.record(appTime);
  return motion;
}

List<int> _positions(MotionRecorder motion) => [
  for (final frame in motion.frames) MovingBox.positionIn(frame.image),
];

/// [count] evenly spaced positions that end at the end of the motion.
List<int> _evenSteps(int count) => [
  for (var step = 1; step <= count; step++) MovingBox.distance * step ~/ count,
];

void main() {
  _testRecorder('AC-1: real speed adds a frame for each 20 ms', (tester) async {
    final motion = await _recordTap(tester, slowdown: 1);

    expect(_positions(motion), _evenSteps(20));
    expect(
      motion.frames.map((frame) => frame.shown),
      everyElement(_frameShown),
    );
  });

  _testRecorder('AC-2: 5× slower adds five times the frames, not app time', (
    tester,
  ) async {
    final start = tester.binding.clock.now();

    final motion = await _recordTap(tester, slowdown: 5);

    expect(_positions(motion), _evenSteps(100));
    expect(
      motion.frames.map((frame) => frame.shown),
      everyElement(_frameShown),
    );
    expect(tester.binding.clock.now().difference(start), MovingBox.duration);
  });

  for (final (appTime, slowdown) in [
    (const Duration(milliseconds: 30), 1),
    (MovingBox.duration, 3),
  ]) {
    _testRecorder(
      'AC-3: $appTime at slowdown $slowdown is recorded to its end',
      (tester) async {
        final start = tester.binding.clock.now();

        await _recordTap(tester, slowdown: slowdown, appTime: appTime);

        final advanced = tester.binding.clock.now().difference(start);
        expect(advanced, greaterThanOrEqualTo(appTime));
        expect(advanced, lessThan(appTime + _frameShown ~/ slowdown));
      },
    );
  }

  _testRecorder('AC-4: a hold adds one frame that no slowdown stretches', (
    tester,
  ) async {
    final motion = await _recordTap(
      tester,
      slowdown: 5,
      appTime: MovingBox.duration ~/ 2,
    );
    final recorded = motion.frames.length;
    final start = tester.binding.clock.now();

    await motion.hold(const Duration(milliseconds: 600));

    expect(motion.frames, hasLength(recorded + 1));
    expect(motion.frames.last.shown, const Duration(milliseconds: 600));
    expect(_positions(motion).last, MovingBox.distance ~/ 2);
    expect(tester.binding.clock.now(), start);
  });

  for (final slowdown in [0, -1, 20001]) {
    _testRecorder('AC-16: a slowdown of $slowdown fails', (tester) async {
      expect(
        () => MotionRecorder(tester, slowdown: slowdown),
        throwsA(isRangeError.having((error) => error.name, 'name', 'slowdown')),
      );
    });
  }

  for (final milliseconds in [19, 0, -1]) {
    _testRecorder('AC-17: a hold of $milliseconds ms fails', (tester) async {
      final motion = MotionRecorder(tester, slowdown: 1);

      await expectLater(
        motion.hold(Duration(milliseconds: milliseconds)),
        throwsA(isArgumentError.having((error) => error.name, 'name', 'shown')),
      );
      expect(motion.frames, isEmpty);
    });
  }

  _testRecorder('AC-17: a hold of 20 ms is the shortest', (tester) async {
    final motion = MotionRecorder(tester, slowdown: 1);

    await motion.hold(_frameShown);

    expect(motion.frames.single.shown, _frameShown);
  });
}
