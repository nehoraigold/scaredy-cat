import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

import 'movie_builder.dart';

/// A minor jump scare at [time], described by its time unless [description]
/// is given.
JumpScare scareAt(Duration time, {String? description}) => JumpScare(
  time: time,
  description: description ?? 'Scare at $time',
  type: JumpScareType.minor,
);

/// A jump scare of [type] at [time], described by its time and type.
JumpScare scareOfTypeAt(Duration time, JumpScareType type) => JumpScare(
  time: time,
  description: '${type.name} scare at $time',
  type: type,
);

/// A movie with one jump scare at each of [times]. Pass [description] when
/// the timer shows it and a time in it would confuse the test or its image.
Movie movieWithScaresAt(
  String title,
  List<Duration> times, {
  Duration? runtime,
  String? description,
}) => buildMovie(
  title: title,
  jumpScares: [
    for (final time in times) scareAt(time, description: description),
  ],
  runtime: runtime,
);

/// A movie with a scare of the given type at each whole second in [types].
Movie movieWithTypedScares(
  Map<int, JumpScareType> types, {
  Duration? runtime,
}) => buildMovie(
  title: 'Typed',
  runtime: runtime,
  jumpScares: [
    for (final MapEntry(key: second, value: type) in types.entries)
      scareOfTypeAt(seconds(second), type),
  ],
);

/// Shorthand for a duration in whole seconds.
Duration seconds(int value) => Duration(seconds: value);
