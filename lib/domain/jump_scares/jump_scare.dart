import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';

class JumpScare {
  const JumpScare({
    required this.time,
    required this.description,
    required this.type,
  });

  final Duration time;
  final String description;
  final JumpScareType type;
}
