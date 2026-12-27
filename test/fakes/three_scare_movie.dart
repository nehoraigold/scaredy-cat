import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movie.dart';

/// The #108 test plan's data: three scares with distinct descriptions, and a
/// runtime past the last one so the movie can finish.
const threeScareMovie = Movie(
  title: 'Three Scares',
  runtime: Duration(minutes: 2, seconds: 30),
  jumpScares: [
    JumpScare(
      time: Duration(seconds: 30),
      description: 'Door slams',
      type: JumpScareType.minor,
    ),
    JumpScare(
      time: Duration(minutes: 1),
      description: 'Ghost in mirror',
      type: JumpScareType.major,
    ),
    JumpScare(
      time: Duration(minutes: 2),
      description: 'Basement twist',
      type: JumpScareType.major,
    ),
  ],
);

/// Every description, in time order.
final threeScareDescriptions = [
  for (final scare in threeScareMovie.jumpScares) scare.description,
];

/// Every timestamp as the scare list shows it, in time order.
const threeScareTimestamps = ['0:00:30', '0:01:00', '0:02:00'];
