import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/movie_row.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../large_text_phone.dart';
import 'movies_list_spoiler_harness.dart';
import 'movies_screen_harness.dart';

const _labelsWithCounts = [
  'Alien, 1979, 7 jump scares',
  'One Shot, 2001, 1 jump scare',
  'Untitled Tape, 12 jump scares',
  'Quiet Film, 2018, No jump scares',
  'Silent Reel, No jump scares',
];
const _labelsWithoutCounts = [
  'Alien, 1979',
  'One Shot, 2001',
  'Untitled Tape',
  'Quiet Film, 2018, No jump scares',
  'Silent Reel, No jump scares',
];

/// In every title of `spoilerMovies`, so a search for it lists them all.
const _queryMatchingAll = 'e';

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

void _expectNoCountHeard() {
  expect(find.semantics.byLabel(scareCount), findsNothing);
  expect(find.semantics.byValue(scareCount), findsNothing);
  expect(find.semantics.byHint(scareCount), findsNothing);
}

void main() {
  testWidgets('#121 AC-12: on, the list and search results are heard with no '
      'count', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSpoilerMovies(tester, stored: true);
    _expectRowsHeardAs(tester, _labelsWithoutCounts);
    _expectNoCountHeard();

    await searchMovies(tester, _queryMatchingAll);

    _expectRowsHeardAs(tester, _labelsWithoutCounts);
    _expectNoCountHeard();
    semantics.dispose();
  });

  testWidgets('#121 AC-13: off, the counts are heard', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSpoilerMovies(tester, stored: false);

    _expectRowsHeardAs(tester, _labelsWithCounts);
    semantics.dispose();
  });

  testWidgets('#121 AC-14: on, a title-only row keeps its height and centers '
      'its one text', (tester) async {
    await pumpSpoilerMovies(tester, stored: true, movies: [untitledTape]);

    final title = find.descendant(of: _row, matching: find.byType(Text));
    expect(title, findsOneWidget);
    expect(tester.getSize(_row).height, AppSizes.movieRowMinHeight);
    expect(
      tester.getCenter(title).dy,
      moreOrLessEquals(tester.getCenter(_row).dy),
    );
  });

  testWidgets('#121 AC-14: on, a long title-only row fits at 2x text on '
      '320 dp', (tester) async {
    useLargeTextOnPhone(tester, surface: const Size(320, 640));
    final longTitle = buildMovie(
      title: List.filled(12, 'Longtitle').join(' '),
      jumpScares: [scareAt(seconds(1))],
    );

    await pumpSpoilerMovies(tester, stored: true, movies: [longTitle]);

    expect(movieRowTexts(tester), [
      [longTitle.title],
    ]);
    expect(tester.takeException(), isNull);
  });
}
