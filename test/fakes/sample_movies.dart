import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

import 'movie_builder.dart';

abstract final class SampleMovies {
  static final haunting = buildMovie(
    title: 'The Haunting',
    director: 'Jane Doe',
    year: '1999',
    runtime: const Duration(minutes: 90),
    jumpScares: const [
      JumpScare(
        time: Duration(minutes: 10),
        description: 'Door slams',
        type: JumpScareType.minor,
      ),
    ],
  );

  static final quietFilm = buildMovie(title: 'Quiet Film');

  static final List<Movie> two = [haunting, quietFilm];
}
