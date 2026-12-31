import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/choices/choice_pill_group.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/movies/sort_filter_sheet.dart';

import '../find_glyph.dart';
import 'sort_filter_harness.dart';

/// The labels a screen reader stops at, in order.
List<String> _spoken(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    if (node.label.isNotEmpty) node.label,
];

void main() {
  testWidgets('#364 AC-51: the button is one node after the heading, with no '
      'value until something is chosen', (tester) async {
    await pumpSortFilterApp(tester);

    final spoken = _spoken(tester);
    expect(
      spoken[spoken.indexOf('All movies') + 1],
      'Sort and filter',
      reason: '$spoken',
    );
    expect(find.semantics.byLabel(RegExp('Sort (&|and) filter')), findsOne);
    final button = tester.getSemantics(sortFilterButton);
    expect(
      button,
      matchesSemantics(
        label: 'Sort and filter',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(button.childrenCount, 0);
  });

  testWidgets("#364 AC-51: the summary is the button's value, and isn't read "
      'on its own', (tester) async {
    await pumpSortFilterApp(tester);

    await choose(tester, ['2010s', 'Fewest scares']);

    expect(
      tester.getSemantics(sortFilterButton),
      matchesSemantics(
        label: 'Sort and filter',
        value: '2010s, Fewest scares',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(find.semantics.byLabel(RegExp('2010s')), findsNothing);
  });

  testWidgets('#364 AC-52: each group is a radio group named once, with a '
      'radio button per pill', (tester) async {
    await pumpSortFilterApp(tester);
    await openSortFilter(tester);
    await tapPill(tester, 'Newest first');

    expect(
      tester.getSemantics(find.text(SortFilterSheet.heading)),
      isSemantics(isHeader: true),
    );
    final groups = find.byType(ChoicePillGroup);
    for (final (index, title) in ['Sort by', 'Released'].indexed) {
      final node = tester.getSemantics(groups.at(index));
      expect(node.role, SemanticsRole.radioGroup);
      expect(node.label, title);
      expect(find.semantics.byLabel(title), findsOne);

      final selected = selectedUnder(tester, title);
      for (final label in pillsUnder(tester, title)) {
        final isSelected = label == selected;
        final pill = tester.getSemantics(pillFor(label));
        expect(
          pill,
          isSemantics(
            label: label,
            isButton: true,
            hasTapAction: true,
            isInMutuallyExclusiveGroup: true,
            hasCheckedState: true,
            isChecked: isSelected,
          ),
        );
        expect(
          find.descendant(
            of: pillFor(label),
            matching: findGlyph(AppGlyph.check),
          ),
          isSelected ? findsOneWidget : findsNothing,
        );
      }
    }
  });

  testWidgets('#364 AC-52: a screen reader can choose a pill', (tester) async {
    await pumpSortFilterApp(tester);
    await openSortFilter(tester);

    tester.semantics.tap(find.semantics.byLabel('A to Z'));
    await tester.pumpAndSettle();

    expect(selectedUnder(tester, SortFilterSheet.sortTitle), 'A to Z');
  });

  testWidgets('#364 AC-53: Show N movies is one live-region button that '
      'follows the count', (tester) async {
    await pumpSortFilterApp(tester);
    await openSortFilter(tester);

    void expectOneLiveButton(String label) {
      expect(find.semantics.byLabel(RegExp(r'^Show \d+ movie')), findsOne);
      expect(
        tester.getSemantics(find.text(label)),
        isSemantics(
          label: label,
          isButton: true,
          isLiveRegion: true,
          hasTapAction: true,
        ),
      );
    }

    expectOneLiveButton('Show 6 movies');
    await tapPill(tester, '2010s');
    expectOneLiveButton('Show 3 movies');
  });
}
