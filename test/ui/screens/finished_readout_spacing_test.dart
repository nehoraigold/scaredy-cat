import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/glyphs/glyph_icon.dart';
import 'package:scaredy_cat/ui/components/timer/elapsed_line.dart';
import 'package:scaredy_cat/ui/components/timer/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../find_glyph.dart';
import 'movie_timer_harness.dart';
import 'timer_ring_harness.dart';

final _conjuring = movieWithScaresAt('The Conjuring', [
  const Duration(minutes: 37, seconds: 6),
], runtime: const Duration(hours: 1, minutes: 52));

Future<void> _finish(WidgetTester tester, AppHarness app) async {
  app.clock.tickAt(_conjuring.runtime!);
  await tester.pumpAndSettle();
}

/// The label, the check and the elapsed line, top to bottom.
List<Rect> _readoutRows(WidgetTester tester) => [
  tester.getRect(find.text(PlaybackPhaseLabel.finished)),
  tester.getRect(findGlyph(AppGlyph.checkCircle)),
  tester.getRect(find.byType(ElapsedLine)),
];

/// The finished readout fits: no overflow, the check at full size, and gaps
/// no bigger than `md`.
void _expectFinishedFits(WidgetTester tester) {
  expect(tester.takeException(), isNull);
  final [label, check, elapsed] = _readoutRows(tester);
  expect(check.size, const Size.square(AppTimerLayout.statusIcon));
  expect(
    tester.widget<GlyphIcon>(findGlyph(AppGlyph.checkCircle)).size,
    const Size.square(AppTimerLayout.statusIcon),
  );
  for (final gap in [check.top - label.bottom, elapsed.top - check.bottom]) {
    expect(gap, inInclusiveRange(0, AppSpacing.md));
  }
  final readout = tester.getRect(find.byType(ScareCountdownHero));
  expect(readout.top, lessThanOrEqualTo(label.top));
  expect(readout.bottom, greaterThanOrEqualTo(elapsed.bottom));
}

void main() {
  testWidgets('finished at 390×844 and 1x: md gaps around the check, the '
      'group centered in the ring', (tester) async {
    final app = await startOnMockupPhone(tester, _conjuring);
    await _finish(tester, app);

    final [label, check, elapsed] = _readoutRows(tester);
    expect(check.top - label.bottom, AppSpacing.md);
    expect(elapsed.top - check.bottom, AppSpacing.md);
    final readout = tester.getRect(find.byType(ScareCountdownHero));
    expect(
      label.top - readout.top,
      closeTo(readout.bottom - elapsed.bottom, 0.5),
    );
    expect(readout.center, tester.getRect(find.byType(TimerRing)).center);
  });

  testWidgets('finished at 360×640 and 2x: the gaps shrink, nothing '
      'overflows', (tester) async {
    final app = await startTimerThenResize(
      tester,
      _conjuring,
      phone,
      elapsed: seconds(30),
    );
    await _finish(tester, app);

    _expectFinishedFits(tester);
  });

  testWidgets('finished on the minimum ring at 2x: nothing overflows', (
    tester,
  ) async {
    final app = await startTimerThenResize(
      tester,
      _conjuring,
      const Size(320, 400),
      elapsed: seconds(30),
    );
    await _finish(tester, app);

    expect(
      tester.getSize(find.byType(TimerRing)),
      const Size.square(AppTimerLayout.timerRingMin),
    );
    _expectFinishedFits(tester);
  });
}
