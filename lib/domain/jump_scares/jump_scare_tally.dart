import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';

/// How many of a movie's jump scares there are, by type.
///
/// Unknown scares count only toward [total], so `major + minor` can be less
/// than [total]: the tally shows what the data says and never guesses a type.
final class JumpScareTally {
  JumpScareTally(Iterable<JumpScare> jumpScares)
    : this._(jumpScares.map((scare) => scare.type).toList(growable: false));

  JumpScareTally._(List<JumpScareType> types)
    : total = types.length,
      major = types.where((type) => type == JumpScareType.major).length,
      minor = types.where((type) => type == JumpScareType.minor).length;

  final int total;
  final int major;
  final int minor;

  bool get isEmpty => total == 0;
}
