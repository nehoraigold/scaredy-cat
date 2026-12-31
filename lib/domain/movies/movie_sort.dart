import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/movies/title_text.dart';

/// An order for the Movies list. Ties go by title, then by list order.
enum MovieSort {
  listOrder(null),
  title(_byTitleAlone),
  newest(_newestFirst),
  fewestScares(_fewestFirst, revealsScareCounts: true);

  const MovieSort(this._compare, {this.revealsScareCounts = false});

  /// Null keeps the list as it is.
  final int Function(Movie a, Movie b)? _compare;

  /// Whether the order tells how many jump scares the movies have.
  final bool revealsScareCounts;

  /// [movies] in this order, as a new unmodifiable list.
  List<Movie> sorted(List<Movie> movies) {
    final compare = _compare;
    if (compare == null) return List.unmodifiable(movies);
    final keyed = [
      for (final (index, movie) in movies.indexed)
        (
          movie: movie,
          title: TitleText.withoutArticle(movie.title),
          index: index,
        ),
    ];
    keyed.sort((a, b) {
      final order = compare(a.movie, b.movie);
      if (order != 0) return order;
      final byTitle = a.title.compareTo(b.title);
      // Dart's sort isn't stable, so equal movies need their list order.
      return byTitle != 0 ? byTitle : a.index.compareTo(b.index);
    });
    return List.unmodifiable(keyed.map((entry) => entry.movie));
  }

  // Every movie ties, which leaves the order to the titles.
  static int _byTitleAlone(Movie a, Movie b) => 0;

  static int _newestFirst(Movie a, Movie b) =>
      switch ((a.releaseYear, b.releaseYear)) {
        (null, null) => 0,
        (null, _) => 1,
        (_, null) => -1,
        (final int yearA, final int yearB) => yearB.compareTo(yearA),
      };

  static int _fewestFirst(Movie a, Movie b) =>
      a.jumpScares.length.compareTo(b.jumpScares.length);
}
