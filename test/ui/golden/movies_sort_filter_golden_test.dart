import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/movies_screen_harness.dart';
import '../screens/sort_filter_harness.dart';
import 'golden_surface.dart';
import 'golden_test_case.dart';

const _textScales = {'1x': 1.0, '2x': 2.0};
const _choice = ['2010s', 'Fewest scares'];

Future<void> _pumpList(
  WidgetTester tester, {
  double textScale = 1,
  bool? spoilerFree,
}) => pumpSortFilterApp(
  tester,
  surface: goldenSurface,
  textScale: textScale,
  spoilerFree: spoilerFree,
);

/// Opens the sheet, chooses [labels] and leaves it open.
Future<void> _openWith(WidgetTester tester, List<String> labels) async {
  await openSortFilter(tester);
  for (final label in labels) {
    await _tapReachable(tester, pillFor(label));
  }
}

/// Taps [target] after scrolling the sheet to it, for large text.
Future<void> _tapReachable(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, List<String> labels) async {
  await _openWith(tester, labels);
  await _tapReachable(tester, showMoviesButton);
}

void main() {
  for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
    testGolden(
      '#364 AC-58: the list with the plain button at text scale $scaleName',
      goldenFile: 'goldens/movies_sort_filter_list_$scaleName.png',
      pumpState: (tester) => _pumpList(tester, textScale: scale),
    );

    testGolden(
      '#364 AC-59: the sheet with nothing chosen at text scale $scaleName',
      goldenFile: 'goldens/movies_sort_filter_sheet_$scaleName.png',
      pumpState: (tester) async {
        await _pumpList(tester, textScale: scale);
        await openSortFilter(tester);
      },
    );

    testGolden(
      '#364 AC-62: the list with a sort and a decade chosen at text scale '
      '$scaleName',
      goldenFile: 'goldens/movies_sort_filter_list_chosen_$scaleName.png',
      pumpState: (tester) async {
        await _pumpList(tester, textScale: scale);
        await _choose(tester, _choice);
      },
    );

    testGolden(
      '#364 AC-63: a search with no match in the decade at text scale '
      '$scaleName',
      goldenFile: 'goldens/movies_sort_filter_no_match_$scaleName.png',
      pumpState: (tester) async {
        await _pumpList(tester, textScale: scale);
        await _choose(tester, ['2010s']);
        await searchMovies(tester, 'alien');
        // Unfocused, so a blinking cursor can't make the image flaky.
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
      },
    );
  }

  testGolden(
    '#364 AC-60: the sheet with a sort and a decade chosen',
    goldenFile: 'goldens/movies_sort_filter_sheet_chosen.png',
    pumpState: (tester) async {
      await _pumpList(tester);
      await _openWith(tester, _choice);
    },
  );

  testGolden(
    '#364 AC-61: the sheet with spoiler-free on',
    goldenFile: 'goldens/movies_sort_filter_sheet_spoiler_free.png',
    pumpState: (tester) async {
      await _pumpList(tester, spoilerFree: true);
      await openSortFilter(tester);
    },
  );
}
