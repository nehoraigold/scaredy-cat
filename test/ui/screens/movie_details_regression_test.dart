import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/bundled_movie_reader.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/movies/movie_details.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/formatting/movies/movie_detail_lines.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/fake_asset_bundle.dart';
import '../../fakes/inline_movie_list_decoder.dart';
import '../../fakes/sample_movies.dart';
import '../app_harness.dart';

Future<List<Movie>> _bundledMovies() => BundledMovieReader(
  bundle: FakeAssetBundle({
    BundledMovieReader.defaultAssetKey: File('assets/movies.json')
        .readAsBytesSync(),
  }),
  decoder: const InlineMovieListDecoder(),
).readAll();

void main() {
  late List<Movie> bundled;

  setUpAll(() async => bundled = await _bundledMovies());

  testWidgets('AC-25: the Movies list cards are unchanged', (tester) async {
    await AppHarness(SampleMovies.two).pump(tester);

    expect(find.byType(MovieRow), findsNWidgets(2));
    expect(find.text('1999 · 1 jump scare'), findsOneWidget);
    expect(find.byType(MovieDetails), findsNothing);
  });

  testWidgets('AC-26: every bundled movie page opens without error', (
    tester,
  ) async {
    expect(bundled, isNotEmpty);
    for (final movie in bundled) {
      final app = AppHarness([movie]);
      await app.pump(tester);
      await app.openMovie(tester, movie.title);

      expect(tester.takeException(), isNull, reason: movie.title);
      expect(find.byType(MovieScreen), findsOneWidget, reason: movie.title);
      final hasDetails = MovieDetailLines.of(movie).isNotEmpty;
      expect(
        find.byType(MovieDetails),
        hasDetails ? findsOneWidget : findsNothing,
        reason: movie.title,
      );
      await app.unmount(tester);
    }
  });
}
