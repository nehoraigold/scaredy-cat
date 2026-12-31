import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/timer/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/timer/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/components/timer/timer_scare_type.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../timer_harness.dart' show tapPlaybackControl;
import 'movie_timer_harness.dart';
import 'next_scare_harness.dart';
import 'timer_ring_harness.dart' show mockupSize;

/// The type shows once, inside the ring: centered, and just over the readout.
void _expectTypeInRing(WidgetTester tester) {
  final ring = tester.getRect(find.byType(TimerRing));
  final type = tester.getRect(find.byType(TimerScareType));
  final readout = tester.getRect(find.byType(ScareCountdownHero));
  expect(ring.intersect(type), type);
  expect(type.center.dx, moreOrLessEquals(ring.center.dx));
  expect(readout.top - type.bottom, moreOrLessEquals(AppSpacing.xs));
  expect(
    find.descendant(
      of: find.byType(NextScareDetails),
      matching: find.byType(GlyphIcon),
    ),
    findsNothing,
  );
}

/// Where the label, the countdown and the elapsed time are, 20 s before the
/// next scare, a scare of [type].
Future<List<Rect>> _readoutRects(
  WidgetTester tester,
  JumpScareType type,
) async {
  final app = await startTimerAt(
    tester,
    10,
    movie: movieOfScares([(30, doorSlams, type)]),
  );
  useSurface(tester, phone, textScale: 1);
  await tester.pumpAndSettle();
  expectDetails(
    tester,
    icon: type == JumpScareType.unknown ? null : type,
    description: doorSlams,
  );
  final rects = [
    for (final text in [PlaybackPhaseLabel.next, '00:20', 'Elapsed 0:00:10'])
      tester.getRect(find.text(text)),
  ];
  await app.unmount(tester);
  return rects;
}

void main() {
  for (final type in [JumpScareType.minor, JumpScareType.major]) {
    for (final spoilerFree in [false, true]) {
      testWidgets('#460 AC-17: ${type.name}, spoiler-free '
          '${spoilerFree ? 'on' : 'off'}: the type is in the ring while '
          'playing, paused and imminent', (tester) async {
        final app = await startTimerAt(
          tester,
          10,
          movie: movieOfScares([(30, doorSlams, type)]),
          spoilerFree: spoilerFree,
        );
        useSurface(tester, mockupSize, textScale: 1);
        await tester.pumpAndSettle();
        void expectType(String label) {
          expect(find.text(label), findsOneWidget);
          expectDetails(
            tester,
            icon: type,
            description: spoilerFree ? null : doorSlams,
          );
          _expectTypeInRing(tester);
        }

        expectType(PlaybackPhaseLabel.next);

        await tapPlaybackControl(tester);
        expectType(PlaybackPhaseLabel.paused);

        await tapPlaybackControl(tester);
        await tickToSecond(tester, app, 25);
        expectType(PlaybackPhaseLabel.imminent);
      });
    }
  }

  testWidgets('#460 AC-18: an unknown type shows nothing in the ring, and '
      'the readout is where it is with a type', (tester) async {
    final withType = await _readoutRects(tester, JumpScareType.minor);
    final withoutType = await _readoutRects(tester, JumpScareType.unknown);

    expect(withoutType, withType);
  });

  testWidgets('#460 AC-23: paused a second before a scare the details are '
      'its own, and exactly at it the next one\'s', (tester) async {
    final app = await startTimerAt(tester, 29);
    await tapPlaybackControl(tester);
    expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
    expectDetails(tester, icon: JumpScareType.minor, description: doorSlams);

    await tapPlaybackControl(tester);
    await tickToSecond(tester, app, 30);
    await tapPlaybackControl(tester);

    expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
    expectDetails(
      tester,
      icon: JumpScareType.major,
      description: ghostInMirror,
    );
  });
}
