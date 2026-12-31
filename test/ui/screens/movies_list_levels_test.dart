import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_level_card.dart';

import '../../fakes/movie_builder.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../settings/general_harness.dart';
import 'movie_page_harness.dart';
import 'movies_list_spoiler_harness.dart';
import 'movies_screen_harness.dart';

/// A movie with [scares] jump scares, the first [major] of them Major.
Movie _mixedMovie(String title, {required int scares, required int major}) =>
    buildMovie(
      title: title,
      jumpScares: [
        for (var i = 1; i <= scares; i++)
          scareOfTypeAt(
            seconds(i),
            i <= major ? JumpScareType.major : JumpScareType.minor,
          ),
      ],
    );

void main() {
  testWidgets('#469 AC-1: on, each row shows its year and level on both sides '
      'of every threshold, and no count', (tester) async {
    await pumpSpoilerMovies(
      tester,
      stored: true,
      movies: [
        movieWithScares('Film A', year: '2001', scares: 1),
        movieWithScares('Film B', year: '2002', scares: 5),
        movieWithScares('Film C', year: '2003', scares: 6),
        movieWithScares('Film D', year: '2004', scares: 14),
        movieWithScares('Film E', year: '2005', scares: 15),
        movieWithScares('Film F', year: '2006', scares: 40),
      ],
    );

    expect(movieRowTexts(tester), [
      ['Film A', '2001 · Tame'],
      ['Film B', '2002 · Tame'],
      ['Film C', '2003 · Moderate'],
      ['Film D', '2004 · Moderate'],
      ['Film E', '2005 · Relentless'],
      ['Film F', '2006 · Relentless'],
    ]);
    expectNoScareCount();
  });

  testWidgets('#469 AC-3: on, warning about major only, each row shows the '
      "same level as its movie's page", (tester) async {
    final levels = {
      _mixedMovie('Film A', scares: 6, major: 1): 'Moderate',
      _mixedMovie('Film B', scares: 15, major: 6): 'Relentless',
    };
    final app = AppHarness([...levels.keys]);
    await storeSpoilerFree(app, value: true);
    await app.preferenceStore.writeBool(ScareFilterPreference.key, value: true);
    await app.pump(tester);
    await tester.pumpAndSettle();

    expect(movieRowTexts(tester), [
      for (final MapEntry(key: movie, value: level) in levels.entries)
        [movie.title, level],
    ]);
    for (final MapEntry(key: movie, value: level) in levels.entries) {
      await app.openMovie(tester, movie.title);
      expect(textsIn(tester, find.byType(ScareLevelCard)).first, level);
      await app.systemBack(tester);
    }
  });

  testWidgets('#469 AC-5: on, movies with no scares say so in the list and in '
      'search results, with no level', (tester) async {
    const rows = [
      ['Quiet Film', '2018 · No jump scares'],
      ['Silent Reel', 'No jump scares'],
    ];
    await pumpSpoilerMovies(
      tester,
      stored: true,
      movies: [quietFilm, silentReel],
    );
    expect(movieRowTexts(tester), rows);
    expectNoScareLevel();

    await searchMovies(tester, queryMatchingAll);

    expect(movieRowTexts(tester), rows);
    expectNoScareLevel();
  });
}
