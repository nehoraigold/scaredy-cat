import 'package:scaredy_cat/domain/spoilers/movie_page_visibility.dart';
import 'package:scaredy_cat/domain/spoilers/movies_list_visibility.dart';
import 'package:scaredy_cat/domain/spoilers/timer_visibility.dart';

/// What each screen may reveal about jump scares, one value per screen.
final class ScareVisibility {
  const ScareVisibility({
    required this.moviesList,
    required this.moviePage,
    required this.timer,
  });

  /// The one place that maps the spoiler-free setting to what shows.
  factory ScareVisibility.preset({required bool isSpoilerFree}) =>
      isSpoilerFree ? spoilerFree : everything;

  static const ScareVisibility everything = ScareVisibility(
    moviesList: MoviesListVisibility(showsCounts: true),
    moviePage: MoviePageVisibility(
      showsCounts: true,
      showsScareTimes: true,
      listStartsOpen: true,
    ),
    timer: TimerVisibility(
      showsCountdown: true,
      showsIntensity: true,
      showsDescription: true,
      showsScareTimes: true,
      showsNextScareWhileHeld: true,
    ),
  );

  static const ScareVisibility spoilerFree = ScareVisibility(
    moviesList: MoviesListVisibility(showsCounts: false),
    moviePage: MoviePageVisibility(
      showsCounts: false,
      showsScareTimes: false,
      listStartsOpen: false,
    ),
    timer: TimerVisibility(
      showsCountdown: true,
      showsIntensity: true,
      showsDescription: false,
      showsScareTimes: false,
      showsNextScareWhileHeld: false,
    ),
  );

  final MoviesListVisibility moviesList;
  final MoviePageVisibility moviePage;
  final TimerVisibility timer;
}
