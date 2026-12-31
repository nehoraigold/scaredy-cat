import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/movies/content_label.dart';
import 'package:scaredy_cat/domain/movies/decade.dart';

class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.jumpScares,
    this.director,
    this.year,
    this.runtime,
    this.contentLabels = const {},
    this.genres = const [],
    this.certification,
    this.cut,
    this.description,
  });

  /// Stable and opaque: compare it, never parse it.
  final String id;
  final String title;
  final String? director;
  final String? year;
  final List<JumpScare> jumpScares;

  /// Null when the movie data has no runtime.
  final Duration? runtime;

  /// Empty when nobody has labeled the movie, never proof of what it lacks.
  final Set<ContentLabel> contentLabels;

  /// As the movie data sends them, in its order. Empty when unknown.
  final List<String> genres;

  /// The US age rating as the movie data sends it. Null when unknown.
  final String? certification;

  /// The cut the scare times match, such as "Theatrical". Null when unknown,
  /// never assumed, because another cut can shift the times.
  final String? cut;

  /// What the movie is about: the premise only, never a spoiler. Null when
  /// unknown.
  final String? description;

  /// Null when [year] is missing or isn't a number.
  int? get releaseYear => int.tryParse(year ?? '');

  Decade? get decade => switch (releaseYear) {
    final int year => Decade.ofYear(year),
    null => null,
  };
}
