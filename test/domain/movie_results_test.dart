import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/movies/movie_sort_filter.dart';
import 'package:scaredy_cat/domain/movies/decade.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_results.dart';
import 'package:scaredy_cat/domain/movies/movie_sort.dart';
import 'package:scaredy_cat/domain/movies/sort_filter_choice.dart';

import '../fakes/sort_filter_movies.dart';

const _the2010s = Decade.ofYear(2010);
const _the1970s = Decade.ofYear(1970);

MovieResults _resultsOf(
  List<Movie> movies, {
  String query = '',
  SortFilterChoice choice = SortFilterChoice.none,
  bool showsScareCounts = true,
}) => MovieResults.of(
  movies,
  query: query,
  choice: choice,
  showsScareCounts: showsScareCounts,
);

List<int> _decades(MovieResults results) => [
  for (final decade in results.decades) decade.firstYear,
];

List<String> _titles(MovieResults results) =>
    SortFilterMovies.titlesOf(results.movies);

void main() {
  test('#364 AC-9: with no query and no choice, everything is listed and '
      'every sort and decade is on offer', () {
    final results = _resultsOf(SortFilterMovies.all);

    expect(results.movies, SortFilterMovies.all);
    expect(_decades(results), [2010, 2000, 1970]);
    expect(results.sorts, MovieSort.values);
    expect(results.applied, SortFilterChoice.none);
    expect(results.applied.isNone, isTrue);
  });

  test('#364 AC-10: the query, the decade and the sort combine, and the '
      'decades on offer ignore the query', () {
    const choice = SortFilterChoice(
      sort: MovieSort.fewestScares,
      decade: _the2010s,
    );

    final matching = _resultsOf(
      SortFilterMovies.all,
      query: 'i',
      choice: choice,
    );
    expect(_titles(matching), SortFilterMovies.from2010sByFewestScares);
    expect(matching.applied, choice);

    final empty = _resultsOf(SortFilterMovies.all, query: 'al', choice: choice);
    expect(empty.movies, isEmpty);
    expect(_decades(empty), [2010, 2000, 1970]);
  });

  test('#364 AC-11: with counts hidden, fewestScares is neither on offer '
      'nor applied', () {
    final results = _resultsOf(
      SortFilterMovies.all,
      choice: const SortFilterChoice(
        sort: MovieSort.fewestScares,
        decade: _the2010s,
      ),
      showsScareCounts: false,
    );

    expect(results.sorts, isNot(contains(MovieSort.fewestScares)));
    expect(results.sorts, hasLength(3));
    expect(results.applied, const SortFilterChoice(decade: _the2010s));
    expect(_titles(results), SortFilterMovies.from2010sInListOrder);
  });

  test('#364 AC-12: a decade that no movie has is not applied until a movie '
      'has it again', () {
    final sortFilter = MovieSortFilter()..chooseDecade(_the1970s);
    addTearDown(sortFilter.dispose);
    final withoutAlien = [...SortFilterMovies.all]
      ..remove(SortFilterMovies.alien);

    final gone = _resultsOf(withoutAlien, choice: sortFilter.choice);
    expect(gone.applied.decade, isNull);
    expect(gone.movies, withoutAlien);

    final back = _resultsOf(SortFilterMovies.all, choice: sortFilter.choice);
    expect(back.applied.decade, _the1970s);
    expect(back.movies, [SortFilterMovies.alien]);
  });

  test('#364 AC-12: an empty list has no movies and no decades', () {
    final results = _resultsOf(
      const [],
      choice: const SortFilterChoice(sort: MovieSort.newest, decade: _the1970s),
    );

    expect(results.movies, isEmpty);
    expect(results.decades, isEmpty);
    expect(results.applied, const SortFilterChoice(sort: MovieSort.newest));
  });
}
