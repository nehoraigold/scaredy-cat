import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../fake_system_insets.dart';
import '../screens/movies_screen_harness.dart';
import '../watch_movie.dart';
import 'golden_test_case.dart';

/// The mockups' phone size. Golden tests render as Android, because they
/// load no iOS system font, so a 26 dp system inset stands in for an
/// iPhone's 34 dp home indicator: the bars sit 26 above the edge on both.
const _iPhone = Size(390, 844);
const _bottomInset = 26.0;
const _statusBar = 47.0;

/// The mockup's list: title, year and scare count, in its order.
const _rows = [
  ('Alien', '1979', 11),
  ('The Babadook', '2014', 11),
  ('The Conjuring', '2013', 12),
  ('The Descent', '2005', 16),
  ('Get Out', '2017', 10),
  ('Halloween', '1978', 13),
  ('Hereditary', '2018', 8),
  ('Insidious', '2010', 24),
  ('It Follows', '2014', 5),
  ('Jaws', '1975', 4),
  ('A Quiet Place', '2018', 14),
  ('The Shining', '1980', 3),
];

/// The playing movie's runtime, and where it is: 42 s before a scare, with
/// the ring at the mockup's 30.6 of 94.25 (stroke-dasharray).
const _runtime = Duration(minutes: 100);
const _elapsed = Duration(seconds: 1948);
const _nextScare = Duration(seconds: 1990);

Movie _movie((String, String, int) row) {
  final (title, year, count) = row;
  final first = title == 'The Conjuring' ? _nextScare : seconds(60);
  return Movie(
    title: title,
    year: year,
    runtime: _runtime,
    jumpScares: [
      for (var i = 0; i < count; i++) scareAt(first + seconds(60 * i)),
    ],
  );
}

Future<AppHarness> _pumpPhone(WidgetTester tester) async {
  fakeSystemInsets(tester, top: _statusBar, homeIndicator: _bottomInset);
  final app = AppHarness([for (final row in _rows) _movie(row)]);
  await app.pump(tester);
  await tester.pumpAndSettle();
  return app;
}

void main() {
  testGolden(
    '#200: Movies, beside docs/design/redesign/movies.png',
    goldenFile: 'goldens/mockup/movies.png',
    surface: _iPhone,
    pumpState: (tester) async {
      final app = await _pumpPhone(tester);
      await app.openMovie(tester, 'The Conjuring');
      await watchMovie(tester);
      app.clock.tickAt(_elapsed);
      await tester.pump();
      await app.systemBack(tester);
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    '#200: Search, beside docs/design/redesign/movies_search.png',
    goldenFile: 'goldens/mockup/movies_search.png',
    surface: _iPhone,
    pumpState: (tester) async {
      await _pumpPhone(tester);
      await searchMovies(tester, 'the');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    '#218: No results, beside docs/design/redesign/movies_no_results.png',
    goldenFile: 'goldens/mockup/movies_no_results.png',
    surface: _iPhone,
    pumpState: (tester) async {
      await _pumpPhone(tester);
      await searchMovies(tester, 'zzz');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    },
  );
}
