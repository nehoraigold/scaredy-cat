import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../screens/compact_timer_harness.dart';
import '../screens/movie_timer_harness.dart';
import '../screens/next_scare_harness.dart';
import '../screens/ring_marks_harness.dart' show spoilerFreeOf;
import '../timer_harness.dart';
import 'golden_scare_description.dart';

/// Scares with a long, a short and a blank description, then none at all.
Movie _scaresUnder(String title) => movieOfScares([
  (30, longestBundledDescription, JumpScareType.major),
  (60, 'Boo', JumpScareType.minor),
  (90, ' ', JumpScareType.major),
], title: title);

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
        movie: _scaresUnder(compactTitle),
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

  for (final textScale in [1.3, 2.0]) {
    testWidgets('#492 AC-5: at ${textScale}x under "Jaws" the ring and the '
        'controls never move through every scare, while paused or as '
        'Spoiler-free is switched', (tester) async {
      final app = await showCompactTimer(
        tester,
        textScale: textScale,
        movie: _scaresUnder('Jaws'),
        second: 0,
      );
      final before = _ringAndControls(tester);
      final spoilerFree = spoilerFreeOf(tester);

      // 30 is exactly on the first scare's time.
      for (final second in [10, 25, 30, 40, 70, 95]) {
        await tickToSecond(tester, app, second);
        expect(_ringAndControls(tester), before, reason: '$second s');

        await tapPlaybackControl(tester);
        expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
        expect(_ringAndControls(tester), before, reason: 'paused at $second');

        for (final value in [true, false]) {
          await spoilerFree.choose(value: value);
          await _pumpChange(tester);
          expect(_ringAndControls(tester), before, reason: '$value, $second s');
        }
        await tapPlaybackControl(tester);
      }
      expect(find.text(PlaybackPhaseLabel.noMore), findsOneWidget);
    });
  }

  for (final (:width, :textScale) in compactViews) {
    for (final title in [...shortTitles, compactTitle, longTitle]) {
      final hasTwoLines =
          title == longTitle || (title == compactTitle && width == 320);
      final side = switch ((width, textScale)) {
        (_, 2) when hasTwoLines => 261,
        (320, _) => 280,
        (_, 2) => 295,
        _ when hasTwoLines => 292,
        _ => 320,
      };
      testWidgets('#476 AC-10, #492 AC-11, #505 AC-27: at ${textScale}x and '
          '$width wide, under "$title", the ring is $side, at least 16 below '
          'the header, over the description', (tester) async {
        await showCompactTimer(
          tester,
          width: width,
          textScale: textScale,
          movie: longestDescribed(title: title),
        );

        final ring = ringRect(tester);
        expect(ring.width, closeTo(side, 1));
        expect(ring.height, ring.width);
        expect(gapAboveRing(tester), greaterThanOrEqualTo(AppSpacing.md));
        expectDescriptionShows(tester, textScale: textScale);
      });
    }
  }
}
