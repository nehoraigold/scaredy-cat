import 'package:scaredy_cat/domain/movies/movie.dart';

import 'movie_builder.dart';
import 'scare_at.dart';

/// The movies the sort and filter tests (#364) list, in list order. No two
/// sorts give the same order, and three decades have one movie or more.
abstract final class SortFilterMovies {
  static final witch = _movie('The Witch', year: '2015', scares: 3);
  static final alien = _movie('Alien', year: '1979', scares: 7);
  static final rec = _movie('[Rec]', year: '2007', scares: 12);
  static final quietPlace = _movie('A Quiet Place', year: '2018', scares: 1);
  static final insidious = _movie('insidious', year: '2010', scares: 7);
  static final lostReel = _movie('Lost Reel', scares: 0);

  static final List<Movie> all = [
    witch,
    alien,
    rec,
    quietPlace,
    insidious,
    lostReel,
  ];

  static const inListOrder = [
    'The Witch',
    'Alien',
    '[Rec]',
    'A Quiet Place',
    'insidious',
    'Lost Reel',
  ];
  static const byTitle = [
    'Alien',
    'insidious',
    'Lost Reel',
    'A Quiet Place',
    '[Rec]',
    'The Witch',
  ];
  static const byNewest = [
    'A Quiet Place',
    'The Witch',
    'insidious',
    '[Rec]',
    'Alien',
    'Lost Reel',
  ];
  static const byFewestScares = [
    'Lost Reel',
    'A Quiet Place',
    'The Witch',
    'Alien',
    'insidious',
    '[Rec]',
  ];
  static const from2010sInListOrder = [
    'The Witch',
    'A Quiet Place',
    'insidious',
  ];
  static const from2010sByFewestScares = [
    'A Quiet Place',
    'The Witch',
    'insidious',
  ];

  /// [all] with each movie's scare count moved to the next movie.
  static List<Movie> get withMovedScares => [
    for (final (index, movie) in all.indexed)
      buildMovie(
        title: movie.title,
        year: movie.year,
        jumpScares: all[(index + 1) % all.length].jumpScares,
      ),
  ];

  static Movie _movie(String title, {required int scares, String? year}) =>
      withScares(title, year: year, scares: scares);

  /// A movie with [scares] jump scares, a second apart.
  static Movie withScares(String title, {required int scares, String? year}) =>
      buildMovie(
        title: title,
        year: year,
        jumpScares: [for (var i = 1; i <= scares; i++) scareAt(seconds(i))],
      );

  static List<String> titlesOf(List<Movie> movies) => [
    for (final movie in movies) movie.title,
  ];
}
