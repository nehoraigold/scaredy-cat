import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/no_match_keyboard_harness.dart';
import 'golden_test_case.dart';

/// Raises the keyboard over a search with no match in [choices].
Future<void> _pumpWithKeyboard(
  WidgetTester tester, {
  List<String> choices = const ['2010s'],
  String query = 'alien',
  double textScale = 1,
}) async {
  await pumpNoMatch(
    tester,
    choices: choices,
    query: query,
    textScale: textScale,
  );
  await moveKeyboard(tester, 300);
  // Unfocused, so a blinking cursor can't make the image flaky.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

void main() {
  testGolden(
    '#481 AC-16: no match in the decade with the keyboard up',
    goldenFile: 'goldens/movies_no_match_keyboard_1x.png',
    pumpState: _pumpWithKeyboard,
  );

  testGolden(
    '#481 AC-16: no match in the decade with the keyboard up at 2x, scrolled '
    'to the button',
    goldenFile: 'goldens/movies_no_match_keyboard_2x_scrolled.png',
    pumpState: (tester) async {
      await _pumpWithKeyboard(tester, textScale: 2);
      await dragNoMatchToEnd(tester);
    },
  );

  testGolden(
    '#481 AC-16: no match with Any time and the keyboard up',
    goldenFile: 'goldens/movies_no_match_keyboard_any_time.png',
    pumpState: (tester) =>
        _pumpWithKeyboard(tester, choices: const [], query: 'zzz'),
  );
}
