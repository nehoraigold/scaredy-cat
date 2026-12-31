import 'package:scaredy_cat/domain/haptics/jump_scare_alert.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';

/// Remembers every jump scare it was asked to warn about.
class RecordingJumpScareAlert implements JumpScareAlert {
  final List<JumpScare> _warned = [];

  /// Called on each warning, so a test can look at other state at that moment.
  void Function(JumpScare jumpScare)? onWarn;

  List<JumpScare> get warned => List.unmodifiable(_warned);

  @override
  void warn(JumpScare jumpScare) {
    _warned.add(jumpScare);
    onWarn?.call(jumpScare);
  }
}
