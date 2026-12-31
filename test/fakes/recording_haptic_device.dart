import 'package:scaredy_cat/domain/haptics/haptic_device.dart';

/// Counts vibrations, and can pretend the platform has no motor.
class RecordingHapticDevice implements HapticDevice {
  RecordingHapticDevice({this.isUnavailable = false});

  @override
  bool isUnavailable;

  int _vibrations = 0;

  int get vibrations => _vibrations;

  @override
  void vibrate() => _vibrations++;
}
