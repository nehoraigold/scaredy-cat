import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movie.dart';

import 'movie_builder.dart';

/// A minor jump scare at [time], described by its time.
JumpScare scareAt(Duration time) => JumpScare(
  time: time,
  description: 'Scare at $time',
  type: JumpScareType.minor,
);

/// A jump scare of [type] at [time], described by its time and type.
JumpScare scareOfTypeAt(Duration time, JumpScareType type) => JumpScare(
  time: time,
  description: '${type.name} scare at $time',
  type: type,
);

/// A movie with one jump scare at each of [times].
Movie movieWithScaresAt(
  String title,
  List<Duration> times, {
  Duration? runtime,
}) => buildMovie(
  title: title,
  jumpScares: times.map(scareAt).toList(),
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
