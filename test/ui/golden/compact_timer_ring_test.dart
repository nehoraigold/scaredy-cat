import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/ui/formatting/playback_phase_label.dart';

import '../screens/compact_timer_harness.dart';
import '../screens/movie_timer_harness.dart';
import '../screens/next_scare_harness.dart';
import '../screens/ring_marks_harness.dart' show spoilerFreeOf;
import '../timer_harness.dart';
import 'golden_scare_description.dart';

/// Scares with a long, a short and a blank description, then none at all.
final _movie = movieOfScares([
  (30, longestBundledDescription, JumpScareType.major),
  (60, 'Boo', JumpScareType.minor),
  (90, ' ', JumpScareType.major),
], title: compactTitle);

/// Pumps the change, and the fade, which follows it a frame later.
Future<void> _pumpChange(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

(Rect, Rect) _ringAndControls(WidgetTester tester) =>
    (ringRect(tester), tester.getRect(bottomBlock));

// Lives here for this folder's real fonts, which decide what fits.
void main() {
  for (final (:width, :textScale) in compactViews) {
    testWidgets('#476 AC-8: at ${textScale}x and $width wide the ring and '
        'the controls never move from one scare to the next', (tester) async {
      final app = await showCompactTimer(
        tester,
        width: width,
        textScale: textScale,
        movie: _movie,
      );
      final before = _ringAndControls(tester);

      await tapPlaybackControl(tester);
      expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
      expect(_ringAndControls(tester), before);
      await tapPlaybackControl(tester);

      for (final (second, label) in [
        (25, PlaybackPhaseLabel.imminent),
        (40, PlaybackPhaseLabel.next),
        (70, PlaybackPhaseLabel.next),
        (95, PlaybackPhaseLabel.noMore),
      ]) {
        await tickToSecond(tester, app, second);
        expect(find.text(label), findsOneWidget);
        expect(_ringAndControls(tester), before, reason: '$second s');
      }
    });
  }

  for (final textScale in [1.3, 2.0]) {
    testWidgets('#476 AC-9: at ${textScale}x switching Spoiler-free mid-movie '
        'changes the description and the fade at once, and nothing moves', (
      tester,
    ) async {
      await showCompactTimer(tester, textScale: textScale);
      final before = _ringAndControls(tester);
      final spoilerFree = spoilerFreeOf(tester);

      await spoilerFree.choose(value: true);
      await _pumpChange(tester);
      expectNothingMore(tester);
      expect(_ringAndControls(tester), before);

      await spoilerFree.choose(value: false);
      await _pumpChange(tester);
      expectDescriptionShows(tester, textScale: textScale);
      expect(_ringAndControls(tester), before);
    });
  }

  for (final (width, textScale, gap, side) in [
    (360.0, 1.3, 12, 240),
    (360.0, 2.0, 8, 240),
    (320.0, 1.3, 16, 241),
    (320.0, 2.0, 8, 240),
  ]) {
    testWidgets('#476 AC-10: at ${textScale}x and $width wide the ring is '
        '$side, $gap below the header', (tester) async {
      await showCompactTimer(tester, width: width, textScale: textScale);

      final ring = ringRect(tester);
      expect(ring.width, closeTo(side, 1));
      expect(ring.height, ring.width);
      expect(gapAboveRing(tester), closeTo(gap, 1));
    });
  }
}
