import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/reduce_motion_settings.dart';
import 'scare_reveal_harness.dart';

const _frame = Duration(milliseconds: 16);

final _longDescription = List.filled(40, 'Something moves in the dark.').join();

final _wordyMovie = buildMovie(
  title: 'Wordy Film',
  jumpScares: [
    for (var minute = 1; minute <= 6; minute++)
      JumpScare(
        time: Duration(minutes: minute),
        description: _longDescription,
        type: JumpScareType.major,
      ),
  ],
);

void main() {
  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('#328 AC-4: with $name the scroll jumps in one frame', (
      tester,
    ) async {
      usePhone(tester, revealPhone);
      useReduceMotionSetting(tester, setting);
      await openLongMovie(tester);
      await scrollToEnd(tester);
      final start = offsetOf(tester);

      await tapRow(tester, tileFromEnd(0));
      final afterOneFrame = offsetOf(tester);
      await tester.pump();

      expect(afterOneFrame, greaterThan(start));
      expect(offsetOf(tester), afterOneFrame);
      expectShown(tester, tileFromEnd(0));
    });
  }

  testWidgets('#328 AC-5: with motion on, the scroll animates', (tester) async {
    usePhone(tester, revealPhone);
    await openLongMovie(tester);
    await scrollToEnd(tester);
    final start = offsetOf(tester);

    await tapRow(tester, tileFromEnd(0));
    // An animation completes only once its duration has passed, so the open
    // completes in this frame, and the scroll's first frame follows.
    await tester.pump(AppMotion.move + _frame);
    await tester.pump();
    await tester.pump(AppMotion.move ~/ 2);
    final midway = offsetOf(tester);
    await tester.pumpAndSettle();

    expect(midway, greaterThan(start));
    expect(midway, lessThan(offsetOf(tester)));
    expectShown(tester, tileFromEnd(0));
  });

  testWidgets('#328 E-2: a scare taller than the screen keeps its top shown', (
    tester,
  ) async {
    usePhone(tester, const Size(320, 568), textScale: 2);
    await openLongMovie(tester, movie: _wordyMovie);
    await scrollToEnd(tester);

    await tapRow(tester, tileFromEnd(0));
    await tester.pumpAndSettle();

    final rect = tester.getRect(tileFromEnd(0));
    expect(rect.height, greaterThan(568));
    expect(rect.top, moreOrLessEquals(0));
  });

  testWidgets('#328 E-3: closing before the open finishes does not scroll', (
    tester,
  ) async {
    usePhone(tester, revealPhone);
    await openLongMovie(tester);
    await scrollToEnd(tester);
    final start = offsetOf(tester);

    await tapRow(tester, tileFromEnd(0));
    await tester.pump(AppMotion.move ~/ 2);
    await tapRow(tester, tileFromEnd(0));
    await tester.pumpAndSettle();

    expect(offsetOf(tester), start);
    expect(tester.takeException(), isNull);
  });

  testWidgets('#328 E-4: a scare removed in the frame it opens is ignored', (
    tester,
  ) async {
    usePhone(tester, revealPhone);
    useReduceMotionSetting(tester, reduceMotionSettings.values.first);
    await openLongMovie(tester);
    await scrollToEnd(tester);

    await tester.tapAt(tester.getRect(tileFromEnd(0)).topCenter);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
