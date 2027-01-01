import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../drawn_text.dart';
import '../timer_harness.dart';
import 'compact_timer_harness.dart';
import 'dot_drag_harness.dart';
import 'movie_timer_harness.dart';
import 'next_scare_harness.dart';
import 'ring_marks_harness.dart' show spoilerFreeOf;
import 'step_picker_harness.dart';
import 'timer_title_harness.dart';

const _releaseToFinish = 'Release to finish';

/// Scares close to the start and at 0:30, under a 2-line title.
final _movie = movieOfScares([
  (3, doorSlams, JumpScareType.minor),
  (30, ghostInMirror, JumpScareType.major),
], title: twoLineTitle);

void main() {
  testWidgets('#510 AC-9: a very long title never moves by itself', (
    tester,
  ) async {
    final app = await showCompactTimer(
      tester,
      textScale: 1,
      movie: longestDescribed(title: veryLongTitle),
    );
    final places = titlePlaces(tester);

    for (var second = 11; second <= 22; second++) {
      app.clock.tickAt(seconds(second));
      await tester.pump(const Duration(seconds: 1));
      expect(titlePlaces(tester), places, reason: '$second s');
    }
    await tester.pumpAndSettle();
    expect(titlePlaces(tester), places);
  });

  testWidgets('#510 AC-12: dragging the dot to both ends and back never moves '
      'a 2-line title', (tester) async {
    final app = await showCompactTimer(
      tester,
      textScale: 1,
      movie: _movie,
      second: 90,
    );
    final places = titlePlaces(tester);
    expect(lineCount(drawnTitle()), 2);

    final finger = await DotFinger.hold(tester);
    expect(isHeld(tester), isTrue);
    expect(titlePlaces(tester), places);

    for (final (turns, shown) in [
      (-0.6, '0:00:00'),
      (1.2, _releaseToFinish),
      (-0.35, '0:02:15'),
    ]) {
      await finger.turn(turns);
      expect(textsIn(heldReadout), contains(shown));
      expect(titlePlaces(tester), places, reason: shown);
    }

    await finger.release();
    expectNotHeld(tester);
    expect(app.clock.elapsed, seconds(135));
    expect(titlePlaces(tester), places);
  });

  testWidgets('#510 AC-13: quick skips across a scare, play/pause, '
      'Spoiler-free and the step picker move nothing under a 2-line title', (
    tester,
  ) async {
    final app = await showCompactTimer(
      tester,
      textScale: 2,
      movie: _movie,
      second: 0,
    );
    List<Rect> places() => [
      ...titlePlaces(tester),
      ringRect(tester),
      tester.getRect(bottomBlock),
    ];
    final before = places();
    expect(lineCount(drawnTitle()), 2);
    void expectStill(String reason) {
      expect(tester.takeException(), isNull, reason: reason);
      expect(places(), before, reason: reason);
    }

    for (final second in [0, 28]) {
      await tickToSecond(tester, app, second);
      for (final skip in [5, -5, 5, -5]) {
        await skipBy(tester, skip);
        expectStill('$skip from $second');
      }
      expect(app.clock.elapsed, seconds(second));

      for (final state in ['paused', 'playing']) {
        await tapPlaybackControl(tester);
        expectStill('$state at $second');
      }
      for (final value in [true, false]) {
        await spoilerFreeOf(tester).choose(value: value);
        await tester.pumpAndSettle();
        expectStill('spoiler-free $value at $second');
      }
      await holdArrow(tester, skipForward);
      expectOpenOver(tester, skipForward);
      expectStill('picker open at $second');
      await tester.tap(stepOption(5));
      await tester.pumpAndSettle();
      expect(stepPicker, findsNothing);
      expectStill('picker closed at $second');
    }
  });
}
