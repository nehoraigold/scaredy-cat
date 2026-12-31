import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/movies/content_label_sheet.dart';
import 'package:scaredy_cat/ui/components/movies/content_label_tags.dart';
import 'package:scaredy_cat/ui/components/sheets/sheet_shell.dart';
import 'package:scaredy_cat/ui/formatting/movies/content_label_rows.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import 'content_labels_harness.dart';
import 'movie_page_harness.dart';

const _goreLabel = 'Contains: gore';

/// What a screen reader goes through, in order.
List<String> _heard(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    node.label,
];

void main() {
  for (final (spoilerFree, summary) in [
    (false, 'Major'),
    (true, 'Scare level'),
  ]) {
    testWidgets('#394 AC-16, AC-17: with spoiler-free $spoilerFree the tags '
        'are one plain node between the details and the rest', (tester) async {
      final handle = tester.ensureSemantics();
      await openMoviePage(tester, goreMovie(), spoilerFree: spoilerFree);

      expect(
        tester.getSemantics(find.bySemanticsLabel(_goreLabel)),
        matchesSemantics(label: _goreLabel),
      );
      expect(find.bySemanticsLabel('gore'), findsNothing);
      final heard = _heard(tester);
      final positions = [
        heard.indexOf('Directed by Robert Wise'),
        heard.indexOf(_goreLabel),
        heard.indexWhere((label) => label.contains(summary)),
        heard.indexOf(MovieScreen.watchLabel),
      ];
      expect(positions, isNot(contains(-1)), reason: '$heard');
      expect(positions, orderedEquals([...positions]..sort()));
      handle.dispose();
    });
  }

  testWidgets('#394 AC-18: tags that overflow are one button that says every '
      'name and opens the sheet', (tester) async {
    final handle = tester.ensureSemantics();
    await openLabelsPage(tester, manyNames);

    final label = 'Contains: ${manyNames.join(', ')}';
    final node = tester.getSemantics(find.bySemanticsLabel(label));
    expect(
      node,
      isSemantics(
        label: label,
        hint: ContentLabelTags.showAllHint,
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(ContentLabelTags.showAllHint, 'Show all labels');
    expect(tagOf(ContentLabelRows.more), findsOneWidget);
    expect(_heard(tester), isNot(contains(ContentLabelRows.more)));

    node.owner!.performAction(node.id, SemanticsAction.tap);
    await tester.pumpAndSettle();
    expect(labelSheet, findsOneWidget);
    handle.dispose();
  });

  testWidgets('#394 AC-19: the sheet reads as a heading, the names and '
      'Close', (tester) async {
    final handle = tester.ensureSemantics();
    await openLabelsPage(tester, manyNames);
    await openLabelSheet(tester);

    expect(ContentLabelSheet.heading, 'This movie contains');
    expect(
      tester.getSemantics(find.text(ContentLabelSheet.heading)),
      isSemantics(label: ContentLabelSheet.heading, isHeader: true),
    );
    expect(find.bySemanticsLabel(manyNames.join(', ')), findsOne);
    expect(
      tester.getSemantics(closeSheetButton),
      isSemantics(label: 'Close', isButton: true, hasTapAction: true),
    );
    expect(find.bySemanticsLabel(SheetShell.dismissLabel), findsOne);
    expect(SheetShell.dismissLabel, 'Dismiss');
    final heard = _heard(tester);
    expect(
      heard.where((label) => manyNames.contains(label)),
      isEmpty,
      reason: 'no name has a node of its own',
    );
    handle.dispose();
  });
}
