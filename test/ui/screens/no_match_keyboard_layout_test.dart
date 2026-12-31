import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import 'movies_screen_harness.dart';
import 'no_match_keyboard_harness.dart';
import 'sort_filter_harness.dart';

const _homeIndicator = 34.0;

void main() {
  testWidgets('#481 AC-5: with the keyboard up, the message and the button '
      'move up under the header and the cat goes', (tester) async {
    await pumpNoMatch(tester);

    await moveKeyboard(tester, 300);

    expectCompact(tester);
    expect(find.text(noMatchIn2010s), findsOneWidget);
    expect(searchAllYearsButton, findsOneWidget);
  });

  testWidgets('#481 AC-6: with search open and no keyboard, the cat shows', (
    tester,
  ) async {
    await pumpNoMatch(tester);

    expect(movieSearchInput, findsOneWidget);
    expectFull(tester);
    expect(searchAllYearsButton, findsOneWidget);
  });

  testWidgets('#481 AC-7: with Any time, the keyboard gives the same compact '
      'layout without the button', (tester) async {
    await pumpNoMatch(tester, query: 'zzz', choices: const []);

    await moveKeyboard(tester, 300);

    expectCompact(tester);
    expect(find.text(MoviesScreen.emptyDetail), findsOneWidget);
    expect(searchAllYearsButton, findsNothing);
  });

  testWidgets('#481 AC-8: with no movies at all, the layout is compact only '
      'while the keyboard is up', (tester) async {
    await pumpNoMatch(tester, query: '', choices: const [], movies: const []);

    await moveKeyboard(tester, 300);
    expectCompact(tester);
    expect(searchAllYearsButton, findsNothing);

    await moveKeyboard(tester, 0);
    expectFull(tester);
  });

  testWidgets('#481 AC-9: the layout switches in one frame, compact for any '
      'keyboard height above 0', (tester) async {
    await pumpNoMatch(tester);

    for (var round = 1; round <= 2; round++) {
      for (final height in <double>[0, 2, 300, 34, 2, 0]) {
        await moveKeyboard(tester, height, homeIndicator: _homeIndicator);

        final reason = 'round $round, keyboard $height';
        final expectLayout = height > 0 ? expectCompact : expectFull;
        expectLayout(tester, reason: reason);
      }
    }
  });

  testWidgets('#481 AC-13: typing with the keyboard up moves between the '
      'compact layout and the results', (tester) async {
    await pumpNoMatch(tester);
    await moveKeyboard(tester, 300);

    await searchMovies(tester, 'alien');
    expectCompact(tester);

    await searchMovies(tester, 'quiet');
    expect(shownTitles(tester), ['A Quiet Place']);
    expect(noMatchTitle, findsNothing);

    await searchMovies(tester, 'alien');
    expectCompact(tester);
  });
}
