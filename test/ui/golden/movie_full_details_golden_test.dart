import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/content_label.dart';

import '../../fakes/full_movie.dart';
import '../screens/full_movie_harness.dart';
import '../screens/movie_page_harness.dart';
import '../screens/movie_timer_harness.dart';
import 'golden_test_case.dart';

const _gore = {ContentLabel.gore};

/// Tall enough for the whole page at 2x text.
const _tallPhone = Size(360, 1200);

void main() {
  for (final (id, name, spoilerFree) in [
    ('AC-23', 'off', false),
    ('AC-24', 'on', true),
  ]) {
    testGolden(
      '#407 $id: the Movie page with every detail, spoiler-free $name',
      goldenFile: 'goldens/movie_screen_full_spoiler_free_$name.png',
      pumpState: (tester) async {
        final movie = buildFullMovie(contentLabels: _gore);
        await openMoviePage(tester, movie, spoilerFree: spoilerFree);
        expectFullyOnScreen(tester, cutNote);
      },
    );
  }

  testGolden(
    '#407 AC-25: the Movie page with genres and a rating, cut unknown',
    goldenFile: 'goldens/movie_screen_full_unknown_cut.png',
    pumpState: (tester) => openMoviePage(
      tester,
      buildFullMovie(cut: null, contentLabels: _gore),
      spoilerFree: false,
    ),
  );

  testGolden(
    '#407 AC-26: the Movie page with no jump scares and a known cut',
    goldenFile: 'goldens/movie_screen_full_no_scares.png',
    pumpState: (tester) => openMoviePage(
      tester,
      buildFullMovie(jumpScares: const [], contentLabels: _gore),
      spoilerFree: false,
    ),
  );

  testGolden(
    '#407 AC-27: the Movie page with 3 genres at 2x text',
    goldenFile: 'goldens/movie_screen_full_2x_text.png',
    surface: _tallPhone,
    pumpState: (tester) async {
      useSurface(tester, _tallPhone);
      final movie = buildFullMovie(
        genres: const ['horror', 'science fiction', 'thriller'],
        contentLabels: _gore,
      );
      await openMoviePage(tester, movie, spoilerFree: false);
    },
  );
}
