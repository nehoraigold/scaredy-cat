import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/next_scare_details.dart';

import '../../fakes/long_movies.dart';
import '../../fakes/movie_builder.dart';
import '../screens/compact_timer_harness.dart';
import '../screens/dot_drag_harness.dart';
import '../screens/timer_fade_harness.dart';
import 'golden_scare_description.dart';

/// 1:40:00 long. Scares with a long, a short and a blank description, then
/// none at all.
final _movie = buildMovie(
  title: compactTitle,
  runtime: minutes(100),
  jumpScares: [
    for (final (minute, description) in [
      (50, longestBundledDescription),
      (60, 'Boo'),
      (70, ' '),
    ])
      JumpScare(
        time: minutes(minute),
        description: description,
        type: JumpScareType.major,
      ),
  ],
);

/// What shows under the ring next to a scare described by [description], or
/// with none left to describe.
void _expectUnderRing(WidgetTester tester, String? description) {
  if (description == null) return expectNothingMore(tester);
  expect(textsIn(find.byType(NextScareDetails)), [description]);
  description == longestBundledDescription
      ? expectDescriptionShows(tester, textScale: 2)
      : expectDialFits(tester);
}

// Lives here for this folder's real fonts, which decide what fits.
void main() {
  for (final spoilerFree in [false, true]) {
    testWidgets(
      '#476 AC-16: at 2x, spoiler-free $spoilerFree, the dot at the '
      'top can be dragged, and the ring stays while the description follows',
      (tester) async {
        await showCompactTimer(
          tester,
          textScale: 2,
          movie: _movie,
          second: 0,
          spoilerFree: spoilerFree,
        );
        expect(gapAboveRing(tester), closeTo(8, 1));
        final ring = ringRect(tester);

        final finger = await DotFinger.hold(tester);
        expect(isHeld(tester), isTrue);

        for (final (turns, elapsed, description) in [
          (0.4, '0:40:00', longestBundledDescription),
          (0.15, '0:55:00', 'Boo'),
          (0.1, '1:05:00', null),
          (0.1, '1:15:00', null),
          (-0.35, '0:40:00', longestBundledDescription),
        ]) {
          await finger.turn(turns);
          expect(textsIn(heldReadout)[1], elapsed);
          _expectUnderRing(tester, spoilerFree ? null : description);
          expect(ringRect(tester), ring);
        }
        await finger.release();
        expectNotHeld(tester);
      },
    );
  }
}
