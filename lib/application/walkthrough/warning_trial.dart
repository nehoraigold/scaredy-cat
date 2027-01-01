import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/domain/haptics/haptic_device.dart';

/// One visit's "Try a warning" button: it feels like a jump scare warning,
/// whatever the warning settings.
class WarningTrial extends ChangeNotifier {
  WarningTrial(this._device);

  final HapticDevice _device;
  bool _hasTried = false;

  /// False when the phone certainly can't vibrate.
  bool get isAvailable => !_device.isUnavailable;

  bool get hasTried => _hasTried;

  /// Vibrates once per call. Notifies only the first time.
  void tryWarning() {
    _device.vibrate();
    if (_hasTried) return;
    _hasTried = true;
    notifyListeners();
  }
}
