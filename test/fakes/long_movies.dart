import 'package:scaredy_cat/domain/movies/movie.dart';

import 'scare_at.dart';

final _scareTimes = [minutes(10), minutes(30), minutes(50)];

/// 1:40:00 long, so 0.01 of its ring is a minute.
final longMovie = movieWithScaresAt(
  'Long Movie',
  _scareTimes,
  runtime: minutes(100),
);

/// The scares of [longMovie] without a runtime, so its ring ends at 50:00.
final endlessMovie = movieWithScaresAt('Endless Movie', _scareTimes);

/// A 1:40:00 long movie with a scare at each of [times].
Movie longMovieWithScaresAt(List<Duration> times) =>
    movieWithScaresAt('Other Scares', times, runtime: minutes(100));

/// Shorthand for minutes and seconds into a movie.
Duration minutes(int minutes, [int seconds = 0]) =>
    Duration(minutes: minutes, seconds: seconds);
