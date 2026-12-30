import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/scare_visibility.dart';
import 'package:scaredy_cat/ui/components/adjust_time_row.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/next_scare_details.dart';
import 'package:scaredy_cat/ui/components/playback_control.dart';
import 'package:scaredy_cat/ui/components/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/components/screen_header.dart';
import 'package:scaredy_cat/ui/components/timer_ring.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../../fakes/scare_at.dart';
import '../find_glyph.dart';
import 'timer_ring_harness.dart';

/// 1:52 long with a scare at 0:37:06, like the timer mockup.
final _conjuring = movieWithScaresAt('The Conjuring', [
  const Duration(minutes: 37, seconds: 6),
], runtime: const Duration(hours: 1, minutes: 52));

const _playing = Duration(minutes: 36, seconds: 24);
const _imminent = Duration(minutes: 36, seconds: 59);

ColorScheme _colors(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(TimerRing))).colorScheme;

void main() {
  testWidgets('AC-11: at 390×844 the 350 ring and the room kept under it are '
      'centered between the header and the adjust row, with the 270×160 '
      'readout in the ring\'s middle', (tester) async {
    await startOnMockupPhone(tester, _conjuring, elapsed: _playing);

    final ring = tester.getRect(find.byType(TimerRing));
    final header = tester.getRect(find.byType(ScreenHeader));
    final row = tester.getRect(find.byType(AdjustTimeRow));
    expect(ring.size, const Size.square(AppSizes.timerRing));
    expect(ring.center.dx, mockupSize.width / 2);
    final roomEnd =
        ring.bottom +
        NextScareDetails.reservedHeight(
          ScareVisibility.everything.timer,
          TextScaler.noScaling,
        );
    expect(ring.top - header.bottom, closeTo(row.top - roomEnd, 0.5));
    final readout = tester.getRect(find.byType(ScareCountdownHero));
    expect(readout.size, AppSizes.timerReadout);
    expect(readout.center, ring.center);
  });

  final noRuntime = movieWithScaresAt('No Runtime', [seconds(100)]);
  for (final (name, movie, at, shown) in [
    ('by runtime', _conjuring, _playing, 2184 / 6720),
    ('by the last scare', noRuntime, seconds(25), 0.25),
    ('clamped past the end', noRuntime, seconds(150), 1.0),
  ]) {
    testWidgets('AC-12: the ring shows playback.progress, $name', (
      tester,
    ) async {
      await startOnMockupPhone(tester, movie, elapsed: at);

      expect(ringPainter(tester).progress, timerPlayback(tester).progress);
      expect(ringPainter(tester).progress, closeTo(shown, 0.0001));
    });
  }

  testWidgets('AC-13, AC-16: imminent turns the dot lilac and the number '
      'and the w600 label red', (tester) async {
    await startOnMockupPhone(tester, _conjuring, elapsed: _imminent);
    final colors = _colors(tester);

    expect(ringPainter(tester).isImminent, isTrue);
    final label = drawnStyle(tester, PlaybackPhaseLabel.imminent);
    expect(label.color, colors.error);
    expect(label.fontWeight, FontWeight.w600);
    expect(drawnStyle(tester, '00:07').color, colors.error);
    expect(find.text('Elapsed 0:36:59'), findsOneWidget);
    expect(ringPainter(tester).progress, closeTo(0.33, 0.001));
  });

  testWidgets('AC-14: at start, 14:29 at 0:00:00, no arc, dot at the top, '
      'and the pause glyph', (tester) async {
    final hereditary = movieWithScaresAt('Hereditary', [
      const Duration(minutes: 14, seconds: 29),
    ]);
    await startOnMockupPhone(tester, hereditary);

    expect(inReadout(find.text(PlaybackPhaseLabel.next)), findsOneWidget);
    expect(inReadout(find.text('14:29')), findsOneWidget);
    expect(inReadout(find.text('Elapsed 0:00:00')), findsOneWidget);
    expect(ringPainter(tester).progress, 0);
    expect(ringPainter(tester).isImminent, isFalse);
    expect(findGlyph(AppGlyph.pause), findsOneWidget);
  });

  testWidgets('AC-15: playing, the label is 18/w400 muted, the number '
      'Bricolage 100/w700 white, the elapsed time w600 white', (tester) async {
    await startOnMockupPhone(tester, _conjuring, elapsed: _playing);
    final colors = _colors(tester);

    final label = drawnStyle(tester, PlaybackPhaseLabel.next);
    expect((label.fontSize, label.fontWeight), (18, FontWeight.w400));
    expect(label.color, colors.onSurfaceVariant);
    final number = drawnStyle(tester, '00:42');
    expect((number.fontSize, number.fontWeight), (100, FontWeight.w700));
    expect(number.letterSpacing, -1);
    expect(number.color, colors.onSurface);
    final elapsed =
        tester.widget<Text>(find.text('Elapsed 0:36:24')).textSpan! as TextSpan;
    final time = elapsed.children!.single as TextSpan;
    expect(time.style!.fontSize, 17);
    expect(time.style!.fontWeight, FontWeight.w600);
    expect(time.style!.color, colors.onSurface);
    expect(elapsed.style!.color, colors.onSurfaceVariant);
  });

  testWidgets('AC-17: paused shows Paused, the white number, the play glyph '
      'and the ring where it was', (tester) async {
    await startOnMockupPhone(tester, _conjuring, elapsed: _playing);
    await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
    await tester.pumpAndSettle();

    expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
    expect(drawnStyle(tester, '00:42').color, _colors(tester).onSurface);
    final play = tester.widget<GlyphIcon>(findGlyph(AppGlyph.play));
    expect(play.size, const Size.square(AppSizes.playbackControlIcon));
    expect(find.byTooltip(PlaybackControl.playLabel), findsOneWidget);
    expect(find.text('Elapsed 0:36:24'), findsOneWidget);
    expect(ringPainter(tester).progress, closeTo(2184 / 6720, 0.0001));
  });

  testWidgets('AC-18: finished, the check and elapsed, a full ring with the '
      'orange dot at the top, and only Back to movies', (tester) async {
    final app = await startOnMockupPhone(tester, _conjuring);
    app.clock.tickAt(_conjuring.runtime!);
    await tester.pumpAndSettle();

    expect(find.text(PlaybackPhaseLabel.finished), findsOneWidget);
    expect(findGlyph(AppGlyph.checkCircle), findsOneWidget);
    expect(find.text('Elapsed 1:52:00'), findsOneWidget);
    expect(ringPainter(tester).progress, 1);
    expect(ringPainter(tester).isImminent, isFalse);
    expect(find.byType(AdjustTimeRow), findsNothing);
    expect(find.byType(PlaybackControl), findsNothing);
  });

  testWidgets('AC-19: no more warnings shows the label and elapsed only', (
    tester,
  ) async {
    await startOnMockupPhone(
      tester,
      _conjuring,
      elapsed: const Duration(minutes: 40),
    );

    expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
    expect(inReadout(find.textContaining(RegExp(r'^\d+:\d\d$'))), findsNothing);
    expect(find.text('Elapsed 0:40:00'), findsOneWidget);
  });

  testWidgets('AC-20, AC-21: the label is a sentence-case live region, the '
      'number is words only, the elapsed line one node', (tester) async {
    final semantics = tester.ensureSemantics();
    await startOnMockupPhone(tester, _conjuring, elapsed: _playing);

    expect(
      tester.getSemantics(find.bySemanticsLabel(PlaybackPhaseLabel.next)),
      isSemantics(isLiveRegion: true),
    );
    expect(find.text(PlaybackPhaseLabel.next.toUpperCase()), findsNothing);
    expect(
      find.bySemanticsLabel('42 seconds to the next scare'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('00:42'), findsNothing);
    expect(find.bySemanticsLabel('Elapsed 0:36:24'), findsOneWidget);
    semantics.dispose();
  });
}
