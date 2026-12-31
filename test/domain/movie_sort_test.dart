import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_sort.dart';

import '../fakes/movie_builder.dart';
import '../fakes/sort_filter_movies.dart';

List<String> _sorted(MovieSort sort, List<Movie> movies) =>
    SortFilterMovies.titlesOf(sort.sorted(movies));

void main() {
  test('#364 AC-1: a movie knows its release year and decade', () {
    Movie from(String? year) => buildMovie(year: year);

    final decades = {
      for (final year in ['1999', '2000', '2009', '2010'])
        year: from(year).decade?.firstYear,
    };
    expect(decades, {'1999': 1990, '2000': 2000, '2009': 2000, '2010': 2010});
    expect(from('2000').decade, from('2009').decade);
    expect(from('2000').decade.hashCode, from('2009').decade.hashCode);
    expect(from('2009').decade, isNot(from('2010').decade));
    for (final year in [null, 'TBA']) {
      expect(from(year).releaseYear, isNull);
      expect(from(year).decade, isNull);
    }
  });

  test('#364 AC-2: listOrder keeps the order', () {
    expect(
      _sorted(MovieSort.listOrder, SortFilterMovies.all),
      SortFilterMovies.inListOrder,
    );
  });

  test('#364 AC-3: title ignores case, punctuation and an article', () {
    expect(
      _sorted(MovieSort.title, SortFilterMovies.all),
      SortFilterMovies.byTitle,
    );
  });

  test('#364 AC-4: title ignores only a whole leading article', () {
    final movies = [
      for (final title in ['Them', 'Anaconda', 'An Echo', "  'The' Fog"])
        buildMovie(title: title),
    ];

    expect(_sorted(MovieSort.title, movies), [
      'Anaconda',
      'An Echo',
      "  'The' Fog",
      'Them',
    ]);
  });

  test('#364 AC-5: newest puts movies with no year last', () {
    expect(
      _sorted(MovieSort.newest, SortFilterMovies.all),
      SortFilterMovies.byNewest,
    );
    final withUnknownYear = [
      ...SortFilterMovies.all,
      buildMovie(title: 'Coming Soon', year: 'TBA'),
    ];
    expect(_sorted(MovieSort.newest, withUnknownYear).skip(5), [
      'Coming Soon',
      'Lost Reel',
    ]);
  });

  test('#364 AC-6: fewestScares puts the lowest count first', () {
    expect(
      _sorted(MovieSort.fewestScares, SortFilterMovies.all),
      SortFilterMovies.byFewestScares,
    );
  });

  test('#364 AC-7: movies of one year go A to Z, never by count', () {
    final movies = [
      SortFilterMovies.withScares('Zulu', year: '2000', scares: 1),
      SortFilterMovies.withScares('Echo', year: '2000', scares: 9),
    ];

    expect(_sorted(MovieSort.newest, movies), ['Echo', 'Zulu']);
  });

  test('#364 AC-8: equal movies keep their list order, and the list given '
      'is never changed', () {
    final movies = [
      ...SortFilterMovies.all,
      for (var i = 0; i < 100; i++)
        buildMovie(id: 'twin-$i', title: 'Twin', year: '2015'),
      buildMovie(title: 'Zodiac', year: '2015'),
    ];
    final before = [...movies];

    for (final sort in MovieSort.values) {
      final twins = sort.sorted(movies).where((movie) => movie.title == 'Twin');

      expect(twins.map((movie) => movie.id), [
        for (var i = 0; i < 100; i++) 'twin-$i',
      ], reason: sort.name);
      expect(movies, before, reason: sort.name);
    }
  });
}
