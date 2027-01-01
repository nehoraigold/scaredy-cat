import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_phase.dart';
import 'package:scaredy_cat/domain/playback/scare_countdown.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_bar.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../../fakes/scare_at.dart';
import '../screens/movie_timer_harness.dart';
import '../screens/timer_ring_harness.dart';
import 'golden_frame.dart';

/// Every line box [text] lays out in has the same top, so it never wrapped.
void _expectOneLine(WidgetTester tester, Finder text) {
  final paragraph = tester.renderObject<RenderParagraph>(text);
  final length = paragraph.text.toPlainText().length;
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: length),
  );
  expect(boxes.map((box) => box.top).toSet(), hasLength(1));
}

/// The drawn text is no wider than the ring's inside and sits within it.
void _expectInsideRing(WidgetTester tester, Finder text) {
  final ring = tester.getRect(find.byType(TimerRing));
  final inside = ring.deflate(AppTimerLayout.timerRingStroke);
  final drawn = tester.getRect(text);
  expect(drawn.width, lessThanOrEqualTo(inside.width));
  expect(drawn.left, greaterThanOrEqualTo(inside.left));
  expect(drawn.right, lessThanOrEqualTo(inside.right));
  expect(drawn.center.dy, inInclusiveRange(inside.top, inside.bottom));
}

Future<void> _showCountdown(
  WidgetTester tester,
  Duration left, {
  required double textScale,
}) async {
  useSurface(tester, phone, textScale: textScale);
  await startTimer(
    tester,
    movieWithScaresAt('Edge', [left]),
    elapsed: Duration.zero,
  );
}

// Lives here for this folder's real fonts: the placeholder test font draws
// every glyph as a full square, far wider than the real text.
void main() {
  testWidgets('#245 AC-9: 9:59:59 is 80 and fits inside the ring at 360×640 '
      'and 1x', (tester) async {
    await _showCountdown(
      tester,
      const Duration(hours: 9, minutes: 59, seconds: 59),
      textScale: 1,
    );

    expect(tester.takeException(), isNull);
    expect(drawnStyle(tester, '9:59:59').fontSize, 80);
    _expectInsideRing(tester, find.text('9:59:59'));
  });

  for (final scale in [1.0, 2.0]) {
    for (final (left, shown) in [
      (seconds(1), '00:01'),
      (const Duration(minutes: 59, seconds: 59), '59:59'),
      (const Duration(hours: 1), '1:00:00'),
      (const Duration(hours: 9, minutes: 59, seconds: 59), '9:59:59'),
    ]) {
      testWidgets('#245 AC-10, E-2: $shown at ${scale}x fits on one line '
          'inside the ring', (tester) async {
        await _showCountdown(tester, left, textScale: scale);

        expect(tester.takeException(), isNull);
        _expectOneLine(tester, find.text(shown));
        _expectInsideRing(tester, find.text(shown));
      });
    }
  }

  testWidgets('#245 E-3: the now-playing bar\'s h:mm:ss at 2x stays on one '
      'line', (tester) async {
    useSurface(tester, phone);
    await tester.pumpWidget(
      GoldenFrame(
        Align(
          alignment: Alignment.bottomCenter,
          child: NowPlayingBar(
            title: 'The Texas Chainsaw Massacre: The Beginning',
            phase: PlaybackPhase.counting,
            countdown: ScareCountdown.until(
              const Duration(hours: 9, minutes: 59, seconds: 59),
              elapsed: Duration.zero,
            ),
            scareFilter: ScareFilter.all,
            progress: 0.3,
            onTap: () {},
            onTogglePlayback: () {},
          ),
        ),
        textScale: 2,
      ),
    );

    expect(tester.takeException(), isNull);
    _expectOneLine(tester, find.text('9:59:59'));
  });
}
