import 'package:material_ui/material_ui.dart';

import '../screens/movies_screen_harness.dart';
import '../watch_movie.dart';
import 'golden_test_case.dart';
import 'mockup_phone.dart';

void main() {
  testGolden(
    '#200: Movies, beside docs/design/redesign/movies.png',
    goldenFile: 'goldens/mockup/movies.png',
    surface: mockupPhone,
    pumpState: (tester) async {
      final app = await pumpMockupPhone(tester);
      await playConjuringThenLeave(tester, app);
    },
  );

  testGolden(
    '#200: Search, beside docs/design/redesign/movies_search.png',
    goldenFile: 'goldens/mockup/movies_search.png',
    surface: mockupPhone,
    pumpState: (tester) async {
      await pumpMockupPhone(tester);
      await searchMovies(tester, 'the');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    '#218: No results, beside docs/design/redesign/movies_no_results.png',
    goldenFile: 'goldens/mockup/movies_no_results.png',
    surface: mockupPhone,
    pumpState: (tester) async {
      await pumpMockupPhone(tester);
      await searchMovies(tester, 'zzz');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    '#201 AC-1: Movie, beside docs/design/redesign/movie.png',
    goldenFile: 'goldens/mockup/movie.png',
    surface: mockupPhone,
    pumpState: (tester) async {
      final app = await pumpMockupPhone(tester);
      await playConjuringThenLeave(tester, app);
      await app.openMovie(tester, mockupHereditary.title);
    },
  );

  testGolden(
    '#201 AC-1: the Switch movie sheet, beside '
    'docs/design/redesign/switch_movie_sheet.png',
    goldenFile: 'goldens/mockup/switch_movie_sheet.png',
    surface: mockupPhone,
    pumpState: (tester) async {
      final app = await pumpMockupPhone(tester);
      await playConjuringThenLeave(tester, app);
      await app.openMovie(tester, mockupHereditary.title);
      await openSwitchSheet(tester);
    },
  );
}
