import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/raised_surface.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../pressed_fill_probe.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'step_picker_slide_harness.dart';

const _inward = Offset(1, 1);
const _down = Offset(0, 1);

/// Places just inside the square of the option they mark, each with the option
/// the finger comes from, as `(name, from, marked, place)`.
final _edges = <(String, int, int, Offset Function(Rect))>[
  ("a corner of 30's square", 15, 30, (square) => square.topLeft + _inward),
  ("a corner of 5's square", 15, 5, (square) => square.bottomRight - _inward),
  ('just above the line over 15', 15, 30, (it) => it.bottomCenter - _down),
  ('just below the line over 15', 30, 15, (it) => it.topCenter + _down),
  ('just above the line under 15', 5, 15, (it) => it.bottomCenter - _down),
  ('just below the line under 15', 15, 5, (it) => it.topCenter + _down),
];

void main() {
  testWidgets('#526 AC-9: exactly the option under the finger is marked, and '
      'nothing else moves or resizes', (tester) async {
    await startSkippingAt(tester, seconds(90));
    final finger = await holdOpen(tester, skipBack);
    expectMarked(tester, null);
    List<Rect> places() => [
      for (final part in [
        find.descendant(of: stepPicker, matching: find.byType(RaisedSurface)),
        for (final step in stepsInOrder) stepOption(step),
        find.byType(TimerRing),
        skipBack,
        find.byType(PlaybackControl),
        skipForward,
      ])
        tester.getRect(part),
    ];
    final before = places();

    for (final step in stepsInOrder) {
      await finger.moveTo(tester.getCenter(stepOption(step)));
      await tester.pump();
      await tester.pump(AppMotion.quick ~/ 2);
      expect(places(), before);
      await tester.pumpAndSettle();
      expectMarked(tester, step);
      expect(places(), before);
    }
  });

  for (final (name, from, step, place) in _edges) {
    testWidgets('#526 AC-10: coming from $from, $name marks and picks $step', (
      tester,
    ) async {
      await startWithSteps(tester, seconds(90), back: step == 30 ? 15 : 30);
      final finger = await holdOpen(tester, skipBack);
      await finger.slideTo(tester, from);

      await finger.slideToPlace(
        tester,
        place(tester.getRect(stepOption(step))),
      );
      expectMarked(tester, step);
      await finger.lift(tester);

      expect(skipNumbers(tester), ['$step', '5']);
    });
  }

  for (final (name, place) in <(String, Offset Function(WidgetTester))>[
    ('the arrow', (tester) => tester.getCenter(skipBack)),
    (
      "the capsule's padding",
      (tester) =>
          tester.getRect(stepPicker).centerLeft +
          const Offset(AppSpacing.xs / 2, 0),
    ),
    (
      'just beside the capsule, where 15 reaches',
      (tester) => tester.getRect(stepPicker).centerLeft - const Offset(2, 0),
    ),
    ('far away', (tester) => tester.getCenter(skipForward)),
  ]) {
    testWidgets('#526 AC-11: moving from an option to $name marks nothing', (
      tester,
    ) async {
      await startSkippingAt(tester, seconds(90));
      final finger = await holdOpen(tester, skipBack);
      await finger.slideTo(tester, 15);
      expectMarked(tester, 15);

      await finger.slideToPlace(tester, place(tester));

      expectMarked(tester, null);
    });
  }

  testWidgets('#526 AC-15: pressing an option with a new touch only fills it, '
      'and lifting picks it', (tester) async {
    await startSkippingAt(tester, seconds(90));
    await holdArrow(tester, skipBack);

    final press = await tester.press(stepOption(15));
    await tester.pump(kLongPressTimeout);
    await tester.pumpAndSettle();
    expect(
      paintedFillColor(tester, pressedFillIn(stepOption(15))),
      AppSurfaceColors.rowPressed,
    );
    expectMarked(tester, null);

    await press.lift(tester);
    expect(skipNumbers(tester), ['15', '5']);
  });

  testWidgets('#526 AC-16: a picked option leaves as it was marked, and the '
      'next picker opens with none marked', (tester) async {
    await startSkippingAt(tester, seconds(90));
    final finger = await holdOpen(tester, skipBack);
    await finger.slideTo(tester, 15);

    await finger.up();
    await tester.pump();
    await tester.pump(AppMotion.quick ~/ 2);
    expectMarked(tester, 15);
    expect(selectedStep(tester), 5);
    await tester.pumpAndSettle();
    expect(stepPicker, findsNothing);

    await holdOpen(tester, skipBack);
    expectMarked(tester, null);
    expect(selectedStep(tester), 15);
  });
}
