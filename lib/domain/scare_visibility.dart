import 'package:scaredy_cat/domain/movie_page_visibility.dart';

/// What each screen may reveal about jump scares, one value per screen.
final class ScareVisibility {
  const ScareVisibility({required this.moviePage});

  /// The one place that maps the spoiler-free setting to what shows.
  factory ScareVisibility.preset({required bool isSpoilerFree}) =>
      isSpoilerFree ? spoilerFree : everything;

  static const ScareVisibility everything = ScareVisibility(
    moviePage: MoviePageVisibility(
      showsCounts: true,
      showsScareTimes: true,
      listStartsOpen: true,
    ),
  );

  static const ScareVisibility spoilerFree = ScareVisibility(
    moviePage: MoviePageVisibility(
      showsCounts: false,
      showsScareTimes: false,
      listStartsOpen: false,
    ),
  );

  final MoviePageVisibility moviePage;
}
