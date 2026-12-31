import 'package:scaredy_cat/domain/content_label.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';

class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.jumpScares,
    this.director,
    this.year,
    this.runtime,
    this.contentLabels = const {},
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
}
