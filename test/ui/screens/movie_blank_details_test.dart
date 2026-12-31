import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/movie_api_v1.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/movies/movie_details.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';

import '../../fakes/movie_payloads.dart';
import 'movie_page_harness.dart';
import 'movies_list_spoiler_harness.dart';

const _title = 'Alien';

final _row = find.byType(MovieRow);
final _details = find.byType(MovieDetails);

/// A movie with one scare, decoded from movie data with [fields].
Movie _decoded(Map<String, Object?> fields) => MovieApiV1.decode(
  MoviePayloads.encodeMovies([
    {
      'title': _title,
      'jumpScares': [
        {'time': '0:00:05'},
      ],
      ...fields,
    },
  ]),
).single;

/// Checks the only Movies row's texts, that they're centered, and its label.
void _expectRow(WidgetTester tester, List<String> texts, String label) {
  expect(movieRowTexts(tester), [texts]);
  final first = tester.getRect(find.text(texts.first));
  final last = tester.getRect(find.text(texts.last));
  expect(
    first.expandToInclude(last).center.dy,
    moreOrLessEquals(tester.getCenter(_row).dy),
  );
  expect(tester.getSemantics(_row).label, label);
}

void main() {
  for (final fields in [
    <String, Object?>{},
    {'year': ''},
    {'year': '  '},
  ]) {
    testWidgets('#468, #469 AC-4: Spoiler-free on, a row with $fields has only '
        'its level', (tester) async {
      await pumpSpoilerMovies(tester, stored: true, movies: [_decoded(fields)]);

      _expectRow(tester, [_title, 'Tame'], '$_title, Tame');
    });

    testWidgets('#468: Spoiler-free off, a row with $fields has only its '
        'count', (tester) async {
      await pumpSpoilerMovies(
        tester,
        stored: false,
        movies: [_decoded(fields)],
      );

      _expectRow(tester, [_title, '1 jump scare'], '$_title, 1 jump scare');
    });
  }

  for (final (spoilerFree, detail, label) in [
    (true, '1979 · Tame', '$_title, 1979, Tame'),
    (false, '1979 · 1 jump scare', '$_title, 1979, 1 jump scare'),
  ]) {
    testWidgets('#468: Spoiler-free $spoilerFree, a row trims its year', (
      tester,
    ) async {
      final movie = _decoded({'year': ' 1979 '});
      await pumpSpoilerMovies(tester, stored: spoilerFree, movies: [movie]);

      _expectRow(tester, [_title, detail], label);
    });
  }

  for (final spoilerFree in [true, false]) {
    testWidgets('#468: Spoiler-free $spoilerFree, the Movie page leaves out a '
        'blank year and director', (tester) async {
      final movie = _decoded({'year': '  ', 'director': ''});
      await openMoviePage(tester, movie, spoilerFree: spoilerFree);

      expect(_details, findsNothing);
    });

    testWidgets('#468: Spoiler-free $spoilerFree, the Movie page trims the '
        'year and director', (tester) async {
      final movie = _decoded({'year': ' 1979 ', 'director': ' Ridley Scott '});
      await openMoviePage(tester, movie, spoilerFree: spoilerFree);

      expect(textsIn(tester, _details), ['1979', 'Directed by Ridley Scott']);
      expect(find.bySemanticsLabel('1979'), findsOne);
      expect(find.bySemanticsLabel('Directed by Ridley Scott'), findsOne);
    });
  }
}
