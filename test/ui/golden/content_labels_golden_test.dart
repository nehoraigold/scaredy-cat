import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movies/content_label_tags.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../screens/content_labels_harness.dart';
import '../screens/movie_page_harness.dart';
import 'golden_frame.dart';
import 'golden_test_case.dart';

/// Tall enough for the counts to show under two rows of tags at 2x text.
const _tallPhone = Size(360, 800);

void main() {
  for (final (name, spoilerFree) in [('off', false), ('on', true)]) {
    testGolden(
      '#394 AC-35: the Movie page with gore, spoiler-free $name',
      goldenFile: 'goldens/movie_screen_gore_spoiler_free_$name.png',
      pumpState: (tester) =>
          openMoviePage(tester, goreMovie(), spoilerFree: spoilerFree),
    );
  }

  testGolden(
    '#394 AC-35: the Movie page with gore and no jump scares',
    goldenFile: 'goldens/movie_screen_gore_no_scares.png',
    pumpState: (tester) => openMoviePage(
      tester,
      goreMovie(jumpScares: const []),
      spoilerFree: false,
    ),
  );

  testGolden(
    '#394 AC-36: the Movie page with more labels than fit',
    goldenFile: 'goldens/movie_screen_labels_overflow.png',
    pumpState: (tester) => openLabelsPage(tester, manyNames),
  );

  testGolden(
    '#394 AC-36: the Movie page with more labels than fit at 2x text',
    goldenFile: 'goldens/movie_screen_labels_overflow_2x.png',
    surface: _tallPhone,
    pumpState: (tester) =>
        openLabelsPage(tester, manyNames, surface: _tallPhone, textScale: 2),
  );

  for (final (suffix, textScale) in [('', 1.0), ('_2x', 2.0)]) {
    testGolden(
      '#394 AC-36: the sheet of every label at ${textScale}x text',
      goldenFile: 'goldens/content_label_sheet$suffix.png',
      pumpState: (tester) async {
        await openLabelsPage(tester, manyNames, textScale: textScale);
        await openLabelSheet(tester);
      },
    );
  }

  testGolden(
    '#394 AC-37: tags that exactly fill two rows, with no "…"',
    goldenFile: 'goldens/content_label_tags_two_rows.png',
    surface: const Size(360, 100),
    pumpState: _pumpExactlyTwoRows,
  );
}

const _rowNames = ['gore', 'body horror', 'needles'];

/// Shows [_rowNames] twice, in a box exactly as wide as one row of them.
Future<void> _pumpExactlyTwoRows(WidgetTester tester) async {
  await _pumpTags(tester, _rowNames, double.infinity);
  final first = tester.getRect(tagOf(_rowNames.first));
  final last = tester.getRect(tagOf(_rowNames.last));

  await _pumpTags(tester, [
    ..._rowNames,
    ..._rowNames,
  ], last.right - first.left);
  expect(shownTagRows(tester), [_rowNames, _rowNames]);
}

Future<void> _pumpTags(WidgetTester tester, List<String> names, double width) =>
    tester.pumpWidget(
      GoldenFrame(
        Padding(
          padding: const EdgeInsets.all(AppSpacing.screenEdge),
          child: SizedBox(
            width: width,
            child: ContentLabelTags(names, onShowAll: () {}),
          ),
        ),
      ),
    );
