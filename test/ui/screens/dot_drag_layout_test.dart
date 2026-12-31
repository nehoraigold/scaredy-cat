import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/timer_ring.dart';
import 'package:scaredy_cat/ui/components/timer_scare_type.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/timer_header.dart';

import '../../fakes/long_movies.dart';
import '../../fakes/movie_builder.dart';
import 'dot_drag_harness.dart';
import 'movie_timer_harness.dart';
import 'next_scare_harness.dart';

/// Scares with a long, a short and no description, then none at all.
final _movie = buildMovie(
  title: 'Boo',
  runtime: minutes(100),
  jumpScares: [
    for (final (minute, description) in [(50, sixLines), (60, 'Boo'), (70, '')])
      JumpScare(
        time: minutes(minute),
        description: description,
        type: JumpScareType.major,
      ),
  ],
);

List<Rect> _pinnedAndRing(WidgetTester tester) => [
  tester.getRect(find.byType(TimerHeader)),
  tester.getRect(find.byType(TimerRing)),
  tester.getRect(bottomBlock),
];

void main() {
  for (final (size, textScale, isScrolled) in const [
    (phone, 1.0, false),
    (phone, 2.0, false),
    (Size(320, 480), 1.0, true),
    (Size(320, 480), 2.0, true),
  ]) {
    for (final spoilerFree in [false, true]) {
      testWidgets('#404 AC-31: at $size and ${textScale}x, scrolled down '
          '$isScrolled, spoiler-free $spoilerFree, nothing moves while held', (
        tester,
      ) async {
        await startOnPhone(
          tester,
          minutes(45),
          movie: _movie,
          spoilerFree: spoilerFree,
        );
        useSurface(tester, size, textScale: textScale);
        await tester.pumpAndSettle();
        final scroll = topBlockPosition(tester);
        // As far as the dot, near the bottom of the ring, still shows.
        if (isScrolled) scroll.jumpTo(min(scroll.maxScrollExtent, 180));
        await tester.pumpAndSettle();
        final before = _pinnedAndRing(tester);
        expect(find.byType(TimerScareType), findsOneWidget);

        final finger = await DotFinger.hold(tester);
        expect(isHeld(tester), isTrue);
        expect(
          find.byType(TimerScareType),
          spoilerFree ? findsNothing : findsOneWidget,
        );
        expect(_pinnedAndRing(tester), before);

        for (final (turns, description) in [
          (0.1, 'Boo'),
          (0.1, null),
          (0.1, null),
          (-0.3, sixLines),
        ]) {
          await finger.turn(turns);
          expect(textsIn(find.byType(NextScareDetails)), [
            if (!spoilerFree) ?description,
          ]);
          expect(_pinnedAndRing(tester), before);
        }
        expect(tester.takeException(), isNull);
        await finger.release();
      });
    }
  }
}
