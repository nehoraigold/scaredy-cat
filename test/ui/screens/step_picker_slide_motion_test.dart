import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'step_picker_slide_harness.dart';

const _full = AppTimerLayout.skipOptionGrowth;
const _frame = Duration(milliseconds: 10);

/// The back arrow's picker with 5 fully marked.
Future<TestGesture> _holdOnFive(WidgetTester tester) async {
  await startSkippingAt(tester, seconds(90));
  final finger = await holdOpen(tester, skipBack);
  await finger.slideTo(tester, 5);
  expectMarked(tester, 5);
  return finger;
}

/// Moves [finger] onto the option for [step] and draws the next frame.
Future<void> _moveOnto(
  WidgetTester tester,
  TestGesture finger,
  int step,
) async {
  await finger.moveTo(tester.getCenter(stepOption(step)));
  await tester.pump();
}

void main() {
  testWidgets('#526 AC-12: one option grows while the other shrinks, over '
      'quick', (tester) async {
    final finger = await _holdOnFive(tester);

    await _moveOnto(tester, finger, 15);
    await tester.pump(AppMotion.quick ~/ 2);
    expect(drawnScale(tester, 5), inExclusiveRange(1, _full));
    expect(drawnScale(tester, 15), inExclusiveRange(1, _full));

    await tester.pump(AppMotion.quick ~/ 2);
    expectMarked(tester, 15);
  });

  testWidgets('#526 AC-12: no frame draws an option bigger than full size', (
    tester,
  ) async {
    final finger = await _holdOnFive(tester);

    await _moveOnto(tester, finger, 15);
    for (var past = _frame; past <= AppMotion.quick * 2; past += _frame) {
      await tester.pump(_frame);
      for (final step in stepsInOrder) {
        expect(drawnScale(tester, step), lessThanOrEqualTo(_full + 1e-6));
      }
    }
  });

  testWidgets('#526 AC-13: going back mid-way continues from the current '
      'sizes', (tester) async {
    final finger = await _holdOnFive(tester);
    List<double> scales() => [
      for (final step in stepsInOrder) drawnScale(tester, step),
    ];

    await _moveOnto(tester, finger, 15);
    await tester.pump(AppMotion.quick ~/ 4);
    final midway = scales();
    expect(midway[1], inExclusiveRange(1, _full));
    await _moveOnto(tester, finger, 5);

    for (final (index, scale) in scales().indexed) {
      expect(scale, closeTo(midway[index], 1e-6));
    }
    await tester.pumpAndSettle();
    expectMarked(tester, 5);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('#526 AC-14: with $name the sizes change in one frame', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      final finger = await _holdOnFive(tester);

      await _moveOnto(tester, finger, 15);
      expectMarked(tester, 15);

      await finger.moveTo(tester.getCenter(skipForward));
      await tester.pump();
      expectMarked(tester, null);
    });
  }
}
