import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';

import '../large_text_phone.dart';
import '../movie_row_space.dart';
import 'movies_list_spoiler_harness.dart';
import 'movies_screen_harness.dart';

const _rowPitch = 71.0;

/// Wraps on any test surface, at any text scale.
final _longTitle = List.filled(16, 'Title').join(' ');

String _mode({required bool spoilerFree}) =>
    'spoiler-free ${spoilerFree ? 'on' : 'off'}';

void main() {
  for (final (id, spoilerFree) in [('AC-1', false), ('AC-2', true)]) {
    testWidgets('#467 $id: at 2x text with ${_mode(spoilerFree: spoilerFree)}, '
        'the first, middle and last rows keep 14 dp above and below', (
      tester,
    ) async {
      useLargeTextOnPhone(tester);
      await pumpSpoilerMovies(
        tester,
        stored: spoilerFree,
        movies: [alien, oneShot, untitledTape],
      );

      expect(
        find.textContaining(scareLevelWord),
        spoilerFree ? findsWidgets : findsNothing,
      );
      for (final row in movieRowSpaces(tester, count: 3)) {
        row.expectTextPlusPadding();
      }
    });
  }

  for (final spoilerFree in [false, true]) {
    testWidgets('#467 AC-3: at 1x text with '
        '${_mode(spoilerFree: spoilerFree)}, first and last rows whose titles '
        'wrap keep 14 dp and grow past 70 dp', (tester) async {
      await pumpSpoilerMovies(
        tester,
        stored: spoilerFree,
        movies: [
          movieWithScares('First $_longTitle', scares: 7),
          oneShot,
          movieWithScares('Last $_longTitle', scares: 7),
        ],
      );

      final rows = movieRowSpaces(tester, count: 3);
      for (final row in [rows.first, rows.last]) {
        expect(row.titleLines, greaterThanOrEqualTo(2));
        expect(row.height, greaterThan(70));
        row.expectTextPlusPadding();
      }
    });

    testWidgets('#467 AC-5: at 1x text with '
        '${_mode(spoilerFree: spoilerFree)}, one-line rows stay 70 dp, '
        'centered and 71 dp apart', (tester) async {
      await pumpSpoilerMovies(tester, stored: spoilerFree);

      final rows = movieRowSpaces(tester, count: spoilerMovies.length);
      for (final row in rows) {
        expect(row.titleLines, 1);
        expect(row.height, 70);
        expect(row.above, moreOrLessEquals(row.below));
      }
      final tops = [
        for (final movie in spoilerMovies)
          tester.getTopLeft(movieCardFor(movie.title)).dy,
      ];
      for (var i = 1; i < tops.length; i++) {
        expect(tops[i] - tops[i - 1], _rowPitch);
      }
    });
  }

  testWidgets('#467 AC-4: at 2x text, a title of 3 or more lines keeps 14 dp '
      'with no overflow', (tester) async {
    useLargeTextOnPhone(tester);
    await pumpSpoilerMovies(
      tester,
      stored: false,
      movies: [movieWithScares(_longTitle, scares: 7)],
    );

    final row = movieRowSpaces(tester, count: 1).single;
    expect(row.titleLines, greaterThanOrEqualTo(3));
    row.expectTextPlusPadding();
    expect(tester.takeException(), isNull);
  });

  testWidgets('#467 AC-6: at 2x text, a lone movie with no year and no scares '
      'keeps 14 dp above and below', (tester) async {
    useLargeTextOnPhone(tester);
    await pumpSpoilerMovies(tester, stored: false, movies: [silentReel]);

    movieRowSpaces(tester, count: 1).single.expectTextPlusPadding();
  });

  testWidgets('#467 AC-7: at 1.3x text, a one-line row keeps 14 dp above and '
      'below', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpSpoilerMovies(tester, stored: false, movies: [alien]);

    final row = movieRowSpaces(tester, count: 1).single;
    expect(row.titleLines, 1);
    expect(row.height, greaterThan(70));
    row.expectTextPlusPadding();
  });

  testWidgets('#467 AC-8: at 2x text on a 320 dp phone, one very long word '
      'keeps 14 dp with no overflow', (tester) async {
    useLargeTextOnPhone(tester, surface: const Size(320, 640));
    await pumpSpoilerMovies(
      tester,
      stored: false,
      movies: [movieWithScares('A' * 40, scares: 7)],
    );

    final row = movieRowSpaces(tester, count: 1).single;
    expect(row.titleLines, greaterThanOrEqualTo(2));
    row.expectTextPlusPadding();
    expect(tester.takeException(), isNull);
  });

  testWidgets('#467 AC-9: at 2x text, each search result keeps 14 dp above '
      'and below', (tester) async {
    useLargeTextOnPhone(tester);
    await pumpSpoilerMovies(
      tester,
      stored: false,
      movies: [alien, oneShot, quietFilm],
    );

    await searchMovies(tester, 'i');

    expect(find.widgetWithText(MovieRow, oneShot.title), findsNothing);
    for (final row in movieRowSpaces(tester, count: 2)) {
      row.expectTextPlusPadding();
    }
  });
}
