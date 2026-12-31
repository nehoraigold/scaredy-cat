import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/content_label.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

import 'movie_builder.dart';

const _twoScares = [
  JumpScare(
    time: Duration(minutes: 34, seconds: 12),
    description: 'Something leaps out',
    type: JumpScareType.major,
  ),
  JumpScare(
    time: Duration(minutes: 52),
    description: 'The cat jumps',
    type: JumpScareType.minor,
  ),
];

/// A movie with every detail the Movie page shows, and two scares.
Movie buildFullMovie({
  List<JumpScare> jumpScares = _twoScares,
  List<String> genres = const ['horror', 'science fiction'],
  String? cut = 'Theatrical',
  Set<ContentLabel> contentLabels = const {},
}) => buildMovie(
  title: 'Alien',
  year: '1979',
  runtime: const Duration(hours: 1, minutes: 57),
  director: 'Ridley Scott',
  jumpScares: jumpScares,
  contentLabels: contentLabels,
  genres: genres,
  certification: 'R',
  cut: cut,
);

/// [buildFullMovie]'s detail lines, as seen and as heard.
const fullMovieLines = [
  '1979 · 1 h 57 min · Rated R',
  'Directed by Ridley Scott',
  'Horror · Science Fiction',
];
const fullMovieSpokenLines = [
  '1979, 1 hour 57 minutes, Rated R',
  'Directed by Ridley Scott',
  'Horror, Science Fiction',
];
