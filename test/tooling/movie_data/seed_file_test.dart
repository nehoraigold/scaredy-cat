import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/movie_data/export_report.dart';
import '../../../tool/movie_data/movie_catalog.dart';
import '../../../tool/movie_data/seed_file.dart';
import '../../../tool/movie_data/tmdb_candidate.dart';
import '../../../tool/movie_data/unclear_match.dart';
import 'export_samples.dart';

Map<String, Object?> _movie(String title, {String year = '2000'}) => {
  'id': 'tmdb-${title.length}$year',
  'title': title,
  'year': year,
  'jumpScares': const <Object?>[],
};

final _movies = [
  _movie('The Thing', year: '2011'),
  _movie('Alien'),
  _movie('A Quiet Place'),
  _movie('The Thing', year: '1982'),
];

void main() {
  test('AC-10: has the source and the movies sorted by title', () {
    final seed = jsonDecode(SeedFile(_movies).render()) as Map<String, Object?>;

    expect(seed['source'], {
      'id': 'wheresthejump',
      'name': "Where's the Jump?",
      'url': 'https://wheresthejump.com/',
    });
    expect(
      [
        for (final movie in seed['movies']! as List<Object?>)
          '${(movie! as Map<String, Object?>)['title']}',
      ],
      ['Alien', 'A Quiet Place', 'The Thing', 'The Thing'],
    );
  });

  test('AC-28: no movies is an empty list', () {
    expect(jsonDecode(const SeedFile([]).render()), containsPair('movies', []));
  });

  test('AC-34: the seed sorts exactly as adding to the catalog does', () {
    final added = _movies.fold(const MovieCatalog([]), (it, m) => it.add(m));
    final seed = jsonDecode(SeedFile(_movies).render()) as Map<String, Object?>;

    expect(seed['movies'], added.movies);
    expect(MovieCatalog.sorted(_movies).movies, added.movies);
  });

  test('AC-29: quotes, accents and other scripts round-trip', () {
    const titles = ['"Rec" Ü', "Freddy's Dead", 'Ça', '呪怨', 'Señor 🎃'];
    final seed = jsonDecode(
      SeedFile([for (final title in titles) _movie(title)]).render(),
    ) as Map<String, Object?>;
    final report = ExportReport()
      ..unclearMatches.add(
        UnclearMatch(ExportSamples.listing('rec', title: titles.first), const [
          TmdbCandidate(id: 1, title: '呪怨', year: null),
        ], 'no clear TMDB match'),
      );
    final review = jsonDecode(report.renderReview()) as Map<String, Object?>;

    expect({
      for (final movie in seed['movies']! as List<Object?>)
        (movie! as Map<String, Object?>)['title'],
    }, titles.toSet());
    expect(jsonEncode(review), contains(jsonEncode(titles.first)));
    expect(jsonEncode(review), contains('呪怨'));
  });
}
