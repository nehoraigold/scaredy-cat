import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/timer/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/components/timer/timer_scare_type.dart';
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

/// Pulls the dial down past its top and lets go, so it starts to bounce back.
Future<void> _pullPastTop(WidgetTester tester) async {
  await tester.drag(find.byType(TimerRing), const Offset(0, 120));
  await tester.pump();
  expect(topBlockPosition(tester).pixels, isNegative);
}

/// Too short for the dial, so it scrolls.
const _tightPhone = Size(320, 400);

void main() {
  for (final wait in const [0, 100, 200, 300]) {
    testWidgets(
      '#404 AC-31: on iOS, the dot can be grabbed $wait ms into the bounce '
      'back from a pull past the top',
      (tester) async {
        await startOnPhone(
          tester,
          minutes(2),
          movie: longMovie,
          size: _tightPhone,
        );
        expect(topBlockPosition(tester).maxScrollExtent, greaterThan(0));
        final before = _pinnedAndRing(tester);
        await _pullPastTop(tester);
        await tester.pump(Duration(milliseconds: wait));

        final finger = await DotFinger.hold(tester);
        expect(tester.takeException(), isNull);
        expect(isHeld(tester), isTrue);
        expect(_pinnedAndRing(tester), before);

        await finger.release();
        expectNotHeld(tester);
        expect(timerPositionOf(tester), minutes(2));
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }

  for (final (size, textScale, isScrolled) in const [
    (phone, 1.0, false),
    (phone, 2.0, false),
    (_tightPhone, 1.0, true),
    (_tightPhone, 2.0, true),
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
