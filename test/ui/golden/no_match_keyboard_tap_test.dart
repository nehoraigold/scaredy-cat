import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../screens/movies_screen_harness.dart';
import '../screens/no_match_keyboard_harness.dart';
import '../screens/sort_filter_harness.dart';

// Lives here for this folder's real fonts: the placeholder font wraps the
// text onto more lines, which puts the button under the search field.
void main() {
  testWidgets('#481 AC-10: two quick taps on Search all years list every '
      'year, keeping the sort and the search', (tester) async {
    await pumpNoMatch(tester, choices: const ['2010s', 'Newest first']);
    await moveKeyboard(tester, 300);

    await tester.tap(searchAllYearsButton);
    await tester.tap(searchAllYearsButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(shownTitles(tester), ['Alien']);
    expectApplied(tester, 'Newest first', heading: 'All movies');
    expect(searchFieldText(tester), 'alien');
    expect(tester.takeException(), isNull);
  });

  testWidgets('#481 AC-11: with no match in any year, Search all years '
      'leaves the compact Any time state', (tester) async {
    await pumpNoMatch(tester, query: 'zzz');
    await moveKeyboard(tester, 300);

    await tester.tap(searchAllYearsButton);
    await tester.pumpAndSettle();

    expectCompact(tester);
    expect(find.text(MoviesScreen.emptyDetail), findsOneWidget);
    expect(searchAllYearsButton, findsNothing);
  });

  testWidgets('#481 AC-12: a tap still counts when the keyboard closes under '
      'the finger', (tester) async {
    await pumpNoMatch(tester);
    await moveKeyboard(tester, 300);

    final finger = await tester.startGesture(
      tester.getCenter(searchAllYearsButton),
    );
    await tester.pump();
    await moveKeyboard(tester, 0);
    expectFull(tester);
    await finger.up();
    await tester.pumpAndSettle();

    expect(shownTitles(tester), ['Alien']);
    expectNothingApplied(tester);
  });
}
