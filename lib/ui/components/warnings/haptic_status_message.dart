import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/status/status_message.dart';

/// The glyph and words Ready shows where the phone can't vibrate: the only
/// place that knows this copy.
abstract final class HapticStatusMessage {
  static const unavailable = StatusMessage(
    AppGlyph.scareWarning,
    'Vibration is unavailable on this device. You will get no alerts, but '
    'the timer still runs.',
    isWarning: true,
  );
}
