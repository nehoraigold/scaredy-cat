import 'package:scaredy_cat/domain/haptics/haptic_device.dart';
import 'package:scaredy_cat/domain/haptics/jump_scare_alert.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare.dart';

/// Vibrates the device at each jump scare.
class HapticJumpScareAlert implements JumpScareAlert {
  const HapticJumpScareAlert(this._device);

  final HapticDevice _device;

  @override
  void warn(JumpScare jumpScare) => _device.vibrate();
}
