import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../large_text_phone.dart';
import 'movies_list_spoiler_harness.dart';
import 'movies_screen_harness.dart';

/// The Movie page's caption for its level, which a row leaves out.
final _levelCaption = RegExp('scare level', caseSensitive: false);

final _row = find.byType(MovieRow);

/// Checks that the rows are one button node each, labeled [labels] in order.
void _expectRowsHeardAs(WidgetTester tester, List<String> labels) {
  expect(_row, findsNWidgets(labels.length));
  for (final (index, label) in labels.indexed) {
    final node = tester.getSemantics(_row.at(index));
    expect(
      node,
      matchesSemantics(label: label, isButton: true, hasTapAction: true),
    );
    expect(node.childrenCount, 0);
    expect(find.semantics.byLabel(label), findsOne);
  }
}

void _expectNotHeard(Pattern words) {
  expect(find.semantics.byLabel(words), findsNothing);
  expect(find.semantics.byValue(words), findsNothing);
  expect(find.semantics.byHint(words), findsNothing);
}

void main() {
  for (final stored in [null, true]) {
    testWidgets('#121 AC-12, #469 AC-7: with $stored stored, the list and '
        'search results are heard with levels and no count', (tester) async {
      void expectLevelsHeard() {
        _expectRowsHeardAs(tester, labelsWithLevels);
        _expectNotHeard(scareCount);
        _expectNotHeard(_levelCaption);
      }

      final semantics = tester.ensureSemantics();
      await pumpSpoilerMovies(tester, stored: stored);
      expectLevelsHeard();

      await searchMovies(tester, queryMatchingAll);

      expectLevelsHeard();
      semantics.dispose();
    });
  }

  testWidgets('#121 AC-13, #469 AC-6: off, the list and search results are '
      'heard with counts and no level', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSpoilerMovies(tester, stored: false);
    _expectRowsHeardAs(tester, labelsWithCounts);
    _expectNotHeard(scareLevelWord);

    await searchMovies(tester, queryMatchingAll);

    _expectRowsHeardAs(tester, labelsWithCounts);
    _expectNotHeard(scareLevelWord);
    semantics.dispose();
  });

  testWidgets('#121 AC-14: on, a row with no year keeps its height and '
      'centers its two lines', (tester) async {
    await pumpSpoilerMovies(tester, stored: true, movies: [untitledTape]);

    final title = tester.getRect(find.text(untitledTape.title));
    final level = tester.getRect(find.text('Relentless'));
    expect(tester.getSize(_row).height, AppSizes.movieRowMinHeight);
    expect(
      title.expandToInclude(level).center.dy,
      moreOrLessEquals(tester.getCenter(_row).dy),
    );
  });

  for (final (year, detail) in [
    ('1979', '1979 · Relentless'),
    (null, 'Relentless'),
  ]) {
    testWidgets('#121 AC-14, #469 AC-15: on, a long title with year $year '
        'keeps its whole level line at 2x text on 320 dp', (tester) async {
      useLargeTextOnPhone(tester, surface: const Size(320, 640));
      final longTitle = movieWithScares(
        List.filled(12, 'Longtitle').join(' '),
        year: year,
        scares: 15,
      );

      await pumpSpoilerMovies(tester, stored: true, movies: [longTitle]);

      expect(tester.takeException(), isNull);
      expect(movieRowTexts(tester), [
        [longTitle.title, detail],
      ]);
      final line = find.text(detail);
      final paragraph = tester.renderObject<RenderParagraph>(line);
      expect(paragraph.didExceedMaxLines, isFalse);
      final row = tester.getRect(_row);
      expect(row.expandToInclude(tester.getRect(line)), row);
    });
  }
}
