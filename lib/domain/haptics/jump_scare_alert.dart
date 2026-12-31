import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';

/// Warns the viewer that a jump scare is happening now.
abstract interface class JumpScareAlert {
  /// Fire-and-forget and must not throw. Takes the jump scare so that later
  /// implementations can vary by type without changing callers.
  void warn(JumpScare jumpScare);
}
