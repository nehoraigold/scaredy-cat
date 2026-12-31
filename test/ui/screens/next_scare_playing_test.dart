import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

import '../timer_harness.dart' show tapPlaybackControl;
import 'movie_timer_harness.dart';
import 'next_scare_harness.dart';
import 'timer_ring_harness.dart' show mockupSize;

final _typeLabel = RegExp(r'^(Minor|Major|Unknown)( scare)?$');

void main() {
  testWidgets('#108 AC-5: off, the minor icon and its word are in the ring, '
      'with the description under it, untapped', (tester) async {
    await startTimerAt(tester, 0);
    useSurface(tester, mockupSize, textScale: 1);
    await tester.pumpAndSettle();

    expectDetails(tester, icon: JumpScareType.minor, description: doorSlams);
    final icon = tester.widget<GlyphIcon>(typeIcon);
    final colors = Theme.of(tester.element(typeIcon)).colorScheme;
    expect((icon.glyph, icon.color), (AppGlyph.scareWarning, colors.secondary));
    final ring = tester.getRect(find.byType(TimerRing));
    final type = tester
        .getRect(typeIcon)
        .expandToInclude(tester.getRect(find.text('Minor')));
    final description = tester.getRect(find.text(doorSlams));
    // Before FittedBox makes room for the test font's wide letters.
    expect(icon.size, const Size.square(32));
    expect(ring.intersect(type), type);
    expect(type.center.dx, moreOrLessEquals(ring.center.dx));
    expect(description.top, greaterThan(ring.bottom));
    expect(description.center.dx, moreOrLessEquals(ring.center.dx));
  });

  testWidgets('#108 AC-6: on, the countdown and the type show, and the '
      'description is nowhere', (tester) async {
    await startTimerAt(tester, 10, spoilerFree: true);

    expect(find.text('00:20'), findsOneWidget);
    expectDetails(tester, icon: JumpScareType.minor, description: null);
    expect(find.text(doorSlams, skipOffstage: false), findsNothing);
  });

  for (final spoilerFree in [false, true]) {
    final mode = spoilerFree ? 'on' : 'off';
    String? unlessHidden(String description) =>
        spoilerFree ? null : description;

    testWidgets('#108 AC-7: $mode, a major scare has the filled red icon', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await startTimerAt(tester, 40, spoilerFree: spoilerFree);

      expectDetails(
        tester,
        icon: JumpScareType.major,
        description: unlessHidden(ghostInMirror),
      );
      final icon = tester.widget<GlyphIcon>(typeIcon);
      final colors = Theme.of(tester.element(typeIcon)).colorScheme;
      expect(
        (icon.glyph, icon.color),
        (AppGlyph.scareWarningMajor, colors.error),
      );
      expect(find.semantics.byLabel('Major scare'), findsOne);
      semantics.dispose();
    });

    testWidgets('#108 AC-8: $mode, an unknown scare has no icon, word or '
        'label', (tester) async {
      final semantics = tester.ensureSemantics();
      await startTimerAt(tester, 65, spoilerFree: spoilerFree);

      expectDetails(
        tester,
        icon: null,
        description: unlessHidden(somethingMoves),
      );
      expect(find.semantics.byLabel(_typeLabel), findsNothing);
      semantics.dispose();
    });

    testWidgets('#108 AC-13: $mode, paused and "Jump scare now" keep the '
        'details, and the icon its own color', (tester) async {
      final app = await startTimerAt(tester, 10, spoilerFree: spoilerFree);
      void expectMinor() => expectDetails(
        tester,
        icon: JumpScareType.minor,
        description: unlessHidden(doorSlams),
      );

      await tapPlaybackControl(tester);
      expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
      expectMinor();

      await tapPlaybackControl(tester);
      await tickToSecond(tester, app, 25);
      expect(find.text(PlaybackPhaseLabel.imminent), findsOneWidget);
      expectMinor();
    });
  }

  testWidgets('#108 AC-9: a blank description leaves only the icon', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await startTimerAt(tester, 10, movie: threeScares(first: ''));

    expect(tester.takeException(), isNull);
    expectDetails(tester, icon: JumpScareType.minor, description: null);
    expect(find.semantics.byLabel('Minor scare'), findsOne);
    semantics.dispose();
  });

  testWidgets('#108 AC-10: the details change with the countdown, exactly '
      'when the scare passes', (tester) async {
    final app = await startTimerAt(tester, 29);
    expect(find.text('00:01'), findsOneWidget);
    expectDetails(tester, icon: JumpScareType.minor, description: doorSlams);

    await tickToSecond(tester, app, 30);

    expect(find.text('00:30'), findsOneWidget);
    expectDetails(
      tester,
      icon: JumpScareType.major,
      description: ghostInMirror,
    );
  });

  testWidgets('#108 AC-11: paused exactly at a scare, the next one shows', (
    tester,
  ) async {
    await startTimerAt(tester, 30);

    await tapPlaybackControl(tester);

    expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
    expectDetails(
      tester,
      icon: JumpScareType.major,
      description: ghostInMirror,
    );
  });

  testWidgets('#108 AC-12: the early warning leaves the details until the '
      'scare itself', (tester) async {
    final app = await startTimerAt(tester, 26);
    expect(app.alert.warned, isEmpty);

    for (final second in [27, 28, 29]) {
      await tickToSecond(tester, app, second);
      expect(app.alert.warned, hasLength(1));
      expectDetails(tester, icon: JumpScareType.minor, description: doorSlams);
    }
  });
}
