import 'package:scaredy_cat/domain/movies/decade.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/movie_sort.dart';
import 'package:scaredy_cat/domain/movies/movies_matching_title.dart';
import 'package:scaredy_cat/domain/movies/sort_filter_choice.dart';

/// What the Movies tab lists, and the sorts and decades it offers.
final class MovieResults {
  const MovieResults._({
    required this.movies,
    required this.sorts,
    required this.decades,
    required this.applied,
  });

  /// The movies of [all] that match [query] and [choice]. A chosen sort or
  /// decade that isn't on offer counts as not chosen.
  factory MovieResults.of(
    List<Movie> all, {
    required String query,
    required SortFilterChoice choice,
    required bool showsScareCounts,
  }) {
    final sorts = [
      for (final sort in MovieSort.values)
        if (showsScareCounts || !sort.revealsScareCounts) sort,
    ];
    final decades = _decadesOf(all);
    final applied = SortFilterChoice(
      sort: sorts.contains(choice.sort) ? choice.sort : MovieSort.listOrder,
      decade: decades.contains(choice.decade) ? choice.decade : null,
    );
    final matches = moviesMatchingTitle(_from(applied.decade, all), query);
    return MovieResults._(
      movies: applied.sort.sorted(matches),
      sorts: List.unmodifiable(sorts),
      decades: decades,
      applied: applied,
    );
  }

  final List<Movie> movies;

  /// The sorts on offer now.
  final List<MovieSort> sorts;

  /// The decades of the whole list, whatever the search, newest first.
  final List<Decade> decades;

  /// The choice without what isn't on offer. Only this may be shown: the
  /// rest could reveal a sort that spoiler-free hides.
  final SortFilterChoice applied;

  static List<Decade> _decadesOf(List<Movie> movies) {
    final decades = {for (final movie in movies) ?movie.decade}.toList()
      ..sort((a, b) => b.firstYear.compareTo(a.firstYear));
    return List.unmodifiable(decades);
  }

  static List<Movie> _from(Decade? decade, List<Movie> movies) => decade == null
      ? movies
      : [
          for (final movie in movies)
            if (movie.decade == decade) movie,
        ];
}
