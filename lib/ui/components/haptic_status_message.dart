import 'package:scaredy_cat/application/haptic_check_status.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/status_message.dart';

/// The glyph and words for each vibration check status: the only place that
/// knows this copy.
abstract final class HapticStatusMessage {
  static StatusMessage of(HapticCheckStatus status) => switch (status) {
    HapticCheckStatus.notTested => notTested,
    HapticCheckStatus.sent || HapticCheckStatus.felt => sent,
    HapticCheckStatus.unavailable => unavailable,
    HapticCheckStatus.notFelt => notFelt,
  };

  static const notTested = StatusMessage(
    AppGlyph.vibrate,
    'Not tested yet. Tap Test vibration to check your phone.',
  );
  static const sent = StatusMessage(
    AppGlyph.checkCircle,
    'Vibration sent. If you felt it, you are set.',
  );
  static const unavailable = StatusMessage(
    AppGlyph.scareWarning,
    'Vibration is unavailable on this device. You will get no alerts, but '
    'the timer still runs.',
    isWarning: true,
  );
  static const notFelt = StatusMessage(
    AppGlyph.scareWarning,
    'No vibration felt. Check that vibration or haptics are on in your phone '
    'settings, then test again.',
    isWarning: true,
  );
}
