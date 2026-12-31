import 'package:scaredy_cat/domain/haptics/haptic_device.dart';
import 'package:scaredy_cat/domain/haptics/jump_scare_alert.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';

/// How the app vibrates.
final class HapticPorts {
  const HapticPorts({
    required this.device,
    required this.jumpScareAlert,
    required this.tapFeedback,
  });

  final HapticDevice device;
  final JumpScareAlert jumpScareAlert;
  final TapFeedback tapFeedback;
}
