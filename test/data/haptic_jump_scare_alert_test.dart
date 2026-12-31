import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/haptics/haptic_jump_scare_alert.dart';

import '../fakes/recording_haptic_device.dart';
import '../fakes/scare_at.dart';

void main() {
  test('AC-33 and #110 AC-5: warn vibrates the device once', () {
    final device = RecordingHapticDevice();

    HapticJumpScareAlert(device).warn(scareAt(seconds(5)));

    expect(device.vibrations, 1);
  });
}
