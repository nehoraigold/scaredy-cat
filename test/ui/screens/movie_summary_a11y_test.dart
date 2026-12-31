import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import 'full_movie_harness.dart' show scareTimesNote;
import 'movie_page_harness.dart';
import 'movie_summary_harness.dart';

Matcher _isSummaryHeading({required bool isExpanded}) => isSemantics(
  label: 'Summary',
  isButton: true,
  isHeader: true,
  hasExpandedState: true,
  isExpanded: isExpanded,
  hasTapAction: true,
);

/// What a screen reader says as it moves through the page.
List<String> _heard(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    node.label,
];

void main() {
  testWidgets('#365 AC-31: "Summary" is one button and heading, and its '
      'semantics tap opens the card', (tester) async {
    final handle = tester.ensureSemantics();
    await openMoviePage(tester, describedMovie(), spoilerFree: false);
    final heading = find.semantics.byLabel('Summary');
    expect(heading, findsOne);
    expect(heading.evaluate().single, _isSummaryHeading(isExpanded: false));

    tester.semantics.tap(heading);
    await tester.pumpAndSettle();

    expect(summaryText, findsOneWidget);
    expect(heading.evaluate().single, _isSummaryHeading(isExpanded: true));
    handle.dispose();
  });

  testWidgets('#365 AC-32: open long text is one node, read between the cut '
      'note and "Jump scares"', (tester) async {
    final handle = tester.ensureSemantics();
    final movie = describedMovie(description: longText, cut: 'Theatrical');
    await openMoviePage(tester, movie, spoilerFree: true);
    expect(find.semantics.byLabel(RegExp('L1')), findsNothing);

    await tapSummary(tester);

    expect(find.semantics.byLabel(RegExp('L1')), findsOne);
    final heard = _heard(tester);
    expect(
      heard.sublist(heard.indexOf(MovieScreen.watchHint)),
      containsAllInOrder([
        MovieScreen.watchHint,
        scareTimesNote,
        'Summary',
        longText,
        'Jump scares',
      ]),
    );

    await tapSummary(tester);
    expect(find.semantics.byLabel(RegExp('L1')), findsNothing);
    handle.dispose();
  });
}
