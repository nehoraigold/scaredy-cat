import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../screens/movies_list_spoiler_harness.dart';
import '../screens/movies_screen_harness.dart';
import 'golden_test_case.dart';

/// Matches no title in [SampleMovies.two], so the empty state shows.
const _queryWithNoMatch = 'Zombie';

/// In every spoiler movie's title but One Shot's.
const _queryWithoutOneShot = 'i';

const _textScales = {'1x': 1.0, '2x': 2.0};

void _useTextScale(WidgetTester tester, double textScale) {
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Pumps the whole app at [textScale]. [SampleMovies.two] has a movie with a
/// year and one scare and a movie with no year and no scares.
Future<void> _pumpMovies(WidgetTester tester, double textScale) async {
  _useTextScale(tester, textScale);
  await AppHarness(SampleMovies.two).pump(tester);
  await tester.pumpAndSettle();
}

Future<void> _search(WidgetTester tester, String query) async {
  await searchMovies(tester, query);
  // Unfocused, so a blinking cursor can't make the image flaky.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

void main() {
  for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
    testGolden(
      'AC-27, AC-28: the movie list at text scale $scaleName',
      goldenFile: 'goldens/movies_list_$scaleName.png',
      pumpState: (tester) => _pumpMovies(tester, scale),
    );

    testGolden(
      'AC-29, AC-30, #200 AC-23: the empty search at text scale $scaleName',
      goldenFile: 'goldens/movies_empty_$scaleName.png',
      pumpState: (tester) async {
        await _pumpMovies(tester, scale);
        await _search(tester, _queryWithNoMatch);
        expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
      },
    );

    testGolden(
      '#121 AC-17, #469 AC-16: the list with spoiler-free on at text scale '
      '$scaleName',
      goldenFile: 'goldens/movies_list_spoiler_free_$scaleName.png',
      pumpState: (tester) async {
        _useTextScale(tester, scale);
        await pumpSpoilerMovies(
          tester,
          stored: true,
          movies: [alien, oneShot, untitledTape, quietFilm],
        );
      },
    );
  }

  testGolden(
    '#121 AC-18, #469 AC-17: search results with spoiler-free on',
    goldenFile: 'goldens/movies_search_results_spoiler_free.png',
    pumpState: (tester) async {
      await pumpSpoilerMovies(
        tester,
        stored: true,
        movies: [alien, oneShot, untitledTape, quietFilm],
      );
      await _search(tester, _queryWithoutOneShot);
    },
  );

  testGolden(
    '#200 AC-23: search open with an empty query',
    goldenFile: 'goldens/movies_search_open.png',
    pumpState: (tester) async {
      await _pumpMovies(tester, 1);
      await _search(tester, '');
    },
  );

  testGolden(
    '#200 AC-23: search open with results',
    goldenFile: 'goldens/movies_search_results.png',
    pumpState: (tester) async {
      await _pumpMovies(tester, 1);
      await _search(tester, 'haunt');
    },
  );
}
