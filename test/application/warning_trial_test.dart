import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/walkthrough/warning_trial.dart';

import '../fakes/recording_haptic_device.dart';

void main() {
  late RecordingHapticDevice device;
  late WarningTrial trial;

  setUp(() {
    device = RecordingHapticDevice();
    trial = WarningTrial(device);
    addTearDown(trial.dispose);
  });

  test('starts untried, without vibrating', () {
    expect(trial.hasTried, isFalse);
    expect(device.vibrations, 0);
  });

  test('vibrates once per try, and notifies only the first time', () {
    final notified = <bool>[];
    trial.addListener(() => notified.add(trial.hasTried));

    trial.tryWarning();
    expect(device.vibrations, 1);
    trial
      ..tryWarning()
      ..tryWarning();

    expect(device.vibrations, 3);
    expect(trial.hasTried, isTrue);
    expect(notified, [true]);
  });

  test('is available unless the phone certainly can\'t vibrate', () {
    expect(trial.isAvailable, isTrue);

    device.isUnavailable = true;
    expect(trial.isAvailable, isFalse);
  });
}
