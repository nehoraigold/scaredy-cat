import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/haptic_check_status.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/haptic_status_message.dart';

void main() {
  test('#254 AC-4: each status has the spec glyph, words and warning flag', () {
    const expected = {
      HapticCheckStatus.notTested: (
        AppGlyph.vibrate,
        'Not tested yet. Tap Test vibration to check your phone.',
        false,
      ),
      HapticCheckStatus.sent: (
        AppGlyph.checkCircle,
        'Vibration sent. If you felt it, you are set.',
        false,
      ),
      HapticCheckStatus.felt: (
        AppGlyph.checkCircle,
        'Vibration sent. If you felt it, you are set.',
        false,
      ),
      HapticCheckStatus.unavailable: (
        AppGlyph.scareWarning,
        'Vibration is unavailable on this device. You will get no alerts, but '
            'the timer still runs.',
        true,
      ),
      HapticCheckStatus.notFelt: (
        AppGlyph.scareWarning,
        'No vibration felt. Check that vibration or haptics are on in your '
            'phone settings, then test again.',
        true,
      ),
    };

    expect(expected.keys, unorderedEquals(HapticCheckStatus.values));
    expected.forEach((status, spec) {
      final message = HapticStatusMessage.of(status);

      expect(
        (message.glyph, message.text, message.isWarning),
        spec,
        reason: status.name,
      );
    });
  });
}
