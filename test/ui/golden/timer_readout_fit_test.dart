import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../fakes/scare_at.dart';
import '../screens/timer_ring_harness.dart';

final _conjuring = movieWithScaresAt('The Conjuring', [
  const Duration(minutes: 37, seconds: 6),
], runtime: const Duration(hours: 1, minutes: 52));

/// The width [text] lays out at, before any `FittedBox` scales it.
double _naturalWidth(WidgetTester tester, Finder text) =>
    tester.renderObject<RenderBox>(text).size.width;

void _expectUnscaled(WidgetTester tester, Finder text) {
  expect(tester.getRect(text).width, _naturalWidth(tester, text));
}

// Lives here for this folder's real fonts: the placeholder test font draws
// every glyph as a full square, far wider than the real text.
void main() {
  testWidgets('AC-22: at 390×844 and 1x nothing in the readout scales', (
    tester,
  ) async {
    await startOnMockupPhone(
      tester,
      _conjuring,
      elapsed: const Duration(minutes: 36, seconds: 24),
    );

    _expectUnscaled(tester, find.text(PlaybackPhaseLabel.next));
    _expectUnscaled(tester, find.text('00:42'));
    _expectUnscaled(tester, find.text('Elapsed 0:36:24'));
  });

  testWidgets('AC-23, #245 AC-9: 1:23:45 is 80 and narrower than 270, '
      'unscaled', (tester) async {
    final long = movieWithScaresAt('Long', [
      const Duration(hours: 1, minutes: 23, seconds: 45),
    ]);
    await startOnMockupPhone(tester, long);

    final number = find.text('1:23:45');
    expect(drawnStyle(tester, '1:23:45').fontSize, 80);
    expect(
      _naturalWidth(tester, number),
      lessThan(AppTimerLayout.timerReadout.width),
    );
    _expectUnscaled(tester, number);
  });
}
