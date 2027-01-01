import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_menu_button.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

import '../app_harness.dart';
import '../drawn_text.dart';
import '../timer_harness.dart';
import 'compact_timer_harness.dart';
import 'end_movie_harness.dart';
import 'next_scare_harness.dart';
import 'ready_screen_harness.dart' show openReady;
import 'timer_fade_harness.dart';

const _shortScreen = Size(360, 640);

/// The bars' height, which isn't inside the safe areas.
const _barsHeight = 72.0;

// The cases that depend on what fits are in test/ui/golden/compact_timer_*,
// for the real fonts. The title here is "Boo", which fits at 2x even in the
// wide test font.
void main() {
  testWidgets('#492 AC-6: the title keeps its normal size at larger text and '
      'the header stays 48 high', (tester) async {
    await showCompactTimer(tester, textScale: 1, movie: threeScares());

    for (final textScale in [1.0, 1.3, 2.0, 3.0]) {
      await showOn(tester, _shortScreen, textScale: textScale);

      final reason = '${textScale}x';
      expect(drawnScale(drawnTitle()), 1, reason: reason);
      expect(
        tester.getSize(find.byType(ScreenHeader)).height,
        48,
        reason: reason,
      );
    }
  });

  testWidgets('#492 AC-6: smaller text still makes the title smaller', (
    tester,
  ) async {
    await showCompactTimer(tester, textScale: 0.85, movie: threeScares());

    expect(drawnScale(drawnTitle()), closeTo(0.85, 0.001));
  });

  // Each text size after the first is a change in the middle of the movie.
  for (final (name, size) in const [
    ('599 inside the safe areas', Size(360, 599 + _barsHeight)),
    ('600 inside the safe areas', Size(360, 600 + _barsHeight)),
    ('a larger phone', Size(390, 844)),
    ('a tablet', Size(800, 1280)),
  ]) {
    testWidgets('#492 AC-7, #510 AC-5: with $name the title never grows past '
        'its normal size, and a new text size applies at once', (tester) async {
      await showCompactTimer(tester, textScale: 1, movie: threeScares());

      for (final textScale in [1.0, 0.85, 1.3, 2.0, 3.0, 0.85, 1.0]) {
        await showOn(tester, size, textScale: textScale);

        expect(
          drawnScale(drawnTitle()),
          closeTo(min(textScale, 1), 0.001),
          reason: '${textScale}x',
        );
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('#492 AC-8: at 2x the title keeps its normal size in every '
      'state', (tester) async {
    final app = await showCompactTimer(
      tester,
      textScale: 2,
      movie: threeScares(),
    );
    void expectNormalSize(String label) {
      expect(find.text(label), findsOneWidget);
      expect(drawnScale(drawnTitle()), 1, reason: label);
    }

    expectNormalSize(PlaybackPhaseLabel.next);
    await tapPlaybackControl(tester);
    expectNormalSize(PlaybackPhaseLabel.paused);
    await tapPlaybackControl(tester);

    for (final (second, label) in [
      (25, PlaybackPhaseLabel.imminent),
      (100, PlaybackPhaseLabel.noMore),
      (180, PlaybackPhaseLabel.finished),
    ]) {
      await tickToSecond(tester, app, second);
      expectNormalSize(label);
    }
  });

  testWidgets('#492 AC-8: at 2x the title keeps its normal size with '
      'spoiler-free on', (tester) async {
    await showCompactTimer(
      tester,
      textScale: 2,
      movie: threeScares(),
      spoilerFree: true,
    );

    expect(drawnScale(drawnTitle()), 1);
  });

  testWidgets("#492 AC-9: on a short screen Movie's title follows the text "
      'size', (tester) async {
    final movie = threeScares();
    final app = AppHarness([movie]);
    await app.pump(tester);
    await app.openMovie(tester, movie.title);
    fakeSystemBars(tester);
    await showOn(tester, _shortScreen, textScale: 2);

    expect(drawnScale(drawnTitle()), 2);
  });

  testWidgets("#492 AC-9: on a short screen Ready's title follows the text "
      'size', (tester) async {
    await openReady(tester, movie: threeScares());
    fakeSystemBars(tester);
    await showOn(tester, _shortScreen, textScale: 2);

    expect(drawnScale(drawnTitle()), 2);
  });

  testWidgets("#492 AC-9: on a short screen the End movie capsule's label "
      'follows the text size', (tester) async {
    await showCompactTimer(tester, textScale: 2, movie: threeScares());
    await openEndMenu(tester);

    expect(find.text(EndMovieMenuButton.endLabel), findsOneWidget);
    expect(drawnScale(drawnTextIn(endMenu)), 2);
  });
}
