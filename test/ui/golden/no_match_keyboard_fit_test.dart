import 'package:flutter_test/flutter_test.dart';

import '../screens/movies_screen_harness.dart';
import '../screens/no_match_keyboard_harness.dart';
import '../screens/sort_filter_harness.dart';

/// Checks that all of [target] is between the header and the search field.
void _expectInView(WidgetTester tester, Finder target) {
  final rect = tester.getRect(target);
  expect(rect.top, greaterThanOrEqualTo(headerBottom(tester)));
  expect(rect.bottom, lessThanOrEqualTo(searchFieldTop(tester)));
}

Future<void> _tapAndExpectAlien(WidgetTester tester) async {
  await tester.tap(searchAllYearsButton);
  await tester.pumpAndSettle();
  expect(shownTitles(tester), ['Alien']);
}

// Lives here for this folder's real fonts: the placeholder font wraps the
// text differently, so what fits above the keyboard would differ.
void main() {
  testWidgets('#481 AC-1: with the keyboard up, the message and Search all '
      'years show above the search field without scrolling', (tester) async {
    await pumpNoMatch(tester);

    await moveKeyboard(tester, 300);

    expect(scrolledBy(tester), 0);
    _expectInView(tester, noMatchTitle);
    _expectInView(tester, find.text(noMatchIn2010s));
    _expectInView(tester, searchAllYearsButton);
    expect(searchAllYearsButton.hitTestable(), findsOneWidget);
  });

  testWidgets('#481 AC-2: Search all years still fits above a 320 dp '
      'keyboard', (tester) async {
    await pumpNoMatch(tester);

    await moveKeyboard(tester, 320);

    expect(scrolledBy(tester), 0);
    _expectInView(tester, searchAllYearsButton);
  });

  for (final (id, reason, keyboard, textScale) in [
    ('AC-3', 'over a 340 dp keyboard', 340.0, 1.0),
    ('AC-4', 'at 2x text', 300.0, 2.0),
  ]) {
    testWidgets('#481 $id: $reason, Search all years scrolls above the '
        'search field and works', (tester) async {
      await pumpNoMatch(tester, textScale: textScale);
      await moveKeyboard(tester, keyboard);

      await dragNoMatchToEnd(tester);

      expect(
        tester.getRect(searchAllYearsButton).bottom,
        lessThanOrEqualTo(searchFieldTop(tester)),
      );
      await _tapAndExpectAlien(tester);
    });
  }
}
