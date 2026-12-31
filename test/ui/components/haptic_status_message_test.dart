import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/warnings/haptic_status_message.dart';

void main() {
  test('#254 AC-4: unavailable has the spec glyph, words and warning flag', () {
    const message = HapticStatusMessage.unavailable;

    expect(message.glyph, AppGlyph.scareWarning);
    expect(
      message.text,
      'Vibration is unavailable on this device. You will get no alerts, but '
      'the timer still runs.',
    );
    expect(message.isWarning, isTrue);
  });
}
