import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/data/movies/bundled_movie_reader.dart';
import 'package:scaredy_cat/data/movies/movie_json_decoder.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../drawn_text.dart';
import '../find_glyph.dart';
import '../screens/compact_timer_harness.dart';
import '../screens/next_scare_harness.dart';
import '../screens/timer_title_harness.dart';

const _conjuring = 'The Conjuring';

/// Wider than the header at its normal size.
const _longWord = 'Supercalifragilisticexpialidocious';

/// The titles of the real movies the app ships with.
List<String> _bundledTitles() => [
  for (final movie in MovieJsonDecoder.decodeList(
    File(BundledMovieReader.defaultAssetKey).readAsStringSync(),
  ))
    if (!movie.title.startsWith('Sample:')) movie.title,
];

// Lives here for this folder's real fonts, which decide what fits.
void main() {
  testWidgets('#510 AC-1: on a small phone "$_conjuring" shows whole on 2 '
      'lines at its normal size', (tester) async {
    await showCompactTimer(
      tester,
      textScale: 1,
      movie: longestDescribed(title: _conjuring),
    );

    expectTitleWhole();
    expect(lineCount(drawnTitle()), 2);
    expect(drawnScale(drawnTitle()), 1);
  });

  test('#510 AC-2: there are real bundled titles to check', () {
    expect(_bundledTitles().length, greaterThanOrEqualTo(22));
  });

  for (final title in _bundledTitles()) {
    testWidgets('#510 AC-2: the bundled title "$title" shows whole at its '
        'normal size on both phones at 1x and 2x', (tester) async {
      await showCompactTimer(
        tester,
        textScale: 1,
        movie: longestDescribed(title: title),
      );

      for (final size in const [Size(360, 640), Size(390, 844)]) {
        for (final textScale in [1.0, 2.0]) {
          await showOn(tester, size, textScale: textScale);

          final reason = '$size at ${textScale}x';
          expectTitleWhole(reason: reason);
          expect(drawnScale(drawnTitle()), 1, reason: reason);
        }
      }
    });
  }

  // The first title then fits on 1 line, and the second keeps 2, under which
  // the finished readout has the least room.
  for (final (title, linesAfter) in [
    (_conjuring, 1),
    ('The Blair Witch Project', 2),
  ]) {
    testWidgets('#510 AC-4: "$title" stays whole once the movie finishes and '
        '"…" goes, and nothing overflows', (tester) async {
      final app = await showCompactTimer(
        tester,
        textScale: 2,
        movie: longestDescribed(title: title),
      );
      expect(lineCount(drawnTitle()), 2);

      await tickToSecond(tester, app, 180);

      expect(find.text(PlaybackPhaseLabel.finished), findsOneWidget);
      expect(tester.takeException(), isNull);
      expectTitleWhole();
      expect(lineCount(drawnTitle()), linesAfter);
      expect(drawnScale(drawnTitle()), 1);
      expect(
        tester.getSize(findGlyph(AppGlyph.checkCircle)),
        const Size.square(AppTimerLayout.statusIcon),
      );
    });
  }

  for (final title in [_longWord, 'The $_longWord Movie']) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('#510 AC-6: at ${textScale}x the long word in "$title" '
          'shrinks to one line', (tester) async {
        await showCompactTimer(
          tester,
          textScale: textScale,
          movie: longestDescribed(title: title),
        );

        expect(linesOfTitleWord(_longWord), 1);
        expect(drawnScale(drawnTitle()), lessThan(1));
        expect(lineCount(drawnTitle()), lessThanOrEqualTo(2));
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final (textScale, side) in [(1.0, 306), (1.3, 292), (2.0, 261)]) {
    testWidgets('#510 AC-14: at ${textScale}x under a 2-line title the ring is '
        '$side wide, clear of the header and the description', (tester) async {
      await showCompactTimer(
        tester,
        textScale: textScale,
        movie: longestDescribed(title: _conjuring),
      );

      expect(lineCount(drawnTitle()), 2);
      expect(ringRect(tester).width, closeTo(side, 1));
      expect(gapAboveRing(tester), greaterThanOrEqualTo(AppSpacing.md));
      expectDescriptionShows(tester, textScale: textScale);
    });
  }
}
