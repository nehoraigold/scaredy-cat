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

/// Shorthand for a duration in whole seconds.
Duration seconds(int value) => Duration(seconds: value);
