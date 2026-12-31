import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/movies/content_label.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

/// A movie with only the fields a test names; the rest are the minimum a
/// valid Movie needs. The id follows the title, so distinct titles never clash.
Movie buildMovie({
  String title = 'Test Movie',
  String? id,
  List<JumpScare> jumpScares = const [],
  String? director,
  String? year,
  Duration? runtime,
  Set<ContentLabel> contentLabels = const {},
  List<String> genres = const [],
  String? certification,
  String? cut,
  String? description,
}) => Movie(
  id: id ?? 'test-$title',
  title: title,
  jumpScares: jumpScares,
  director: director,
  year: year,
  runtime: runtime,
  contentLabels: contentLabels,
  genres: genres,
  certification: certification,
  cut: cut,
  description: description,
);
