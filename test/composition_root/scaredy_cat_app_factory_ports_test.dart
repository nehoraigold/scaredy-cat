import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app.dart';
import 'package:scaredy_cat/composition_root/scaredy_cat_app_factory.dart';
import 'package:scaredy_cat/composition_root/startup_inputs.dart';
import 'package:scaredy_cat/data/device/lifecycle_app_use.dart';
import 'package:scaredy_cat/data/device/lifecycle_app_visibility.dart';
import 'package:scaredy_cat/data/device/wakelock_plus_screen_wake_lock.dart';
import 'package:scaredy_cat/data/haptics/haptic_jump_scare_alert.dart';
import 'package:scaredy_cat/data/haptics/haptic_tap_feedback.dart';
import 'package:scaredy_cat/data/haptics/platform_haptic_device.dart';
import 'package:scaredy_cat/data/playback/async_one_shot_timer.dart';
import 'package:scaredy_cat/data/warnings/local_notification_background_warnings.dart';
import 'package:scaredy_cat/data/warnings/local_notification_warning_test.dart';
import 'package:scaredy_cat/data/warnings/no_background_warnings.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';

import '../fakes/use_shared_preferences_platform.dart';
import 'startup_harness.dart';

ScaredyCatApp _createFrom(StartupInputs inputs) {
  useSharedPreferencesPlatform(InMemorySharedPreferencesAsync.empty());
  return ScaredyCatAppFactory.create(inputs);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('#494 AC-11: on an Android phone', () {
    test('the clock comes from the startup inputs and the auto-end timer is '
        'real', () {
      final inputs = StartupHarness().inputs;
      final timers = _createFrom(inputs).playbackTimers;

      expect(timers.createClock, same(inputs.createPlaybackClock));
      expect(timers.createAutoEndTimer(), isA<AsyncOneShotTimer>());
    });

    test('the haptics are real', () {
      final haptics = _createFrom(StartupHarness().inputs).haptics;

      expect(haptics.device, isA<PlatformHapticDevice>());
      expect(haptics.jumpScareAlert, isA<HapticJumpScareAlert>());
      expect(haptics.tapFeedback, isA<HapticTapFeedback>());
    });

    test('the device ports are real', () {
      final device = _createFrom(StartupHarness().inputs).device;
      final visibility = device.createAppVisibility();
      final appUse = device.createAppUse();
      addTearDown(visibility.dispose);
      addTearDown(appUse.dispose);

      expect(visibility, isA<LifecycleAppVisibility>());
      expect(appUse, isA<LifecycleAppUse>());
      expect(device.screenWakeLock, isA<WakelockPlusScreenWakeLock>());
    });

    test('background warnings are notifications on the phone', () {
      final ports = _createFrom(StartupHarness().inputs).backgroundWarnings;

      expect(ports.permission, isA<LocalNotificationBackgroundWarnings>());
      expect(ports.scheduler, same(ports.permission));
      expect(ports.testSender, isA<LocalNotificationWarningTest>());
      expect(ports.destination, WarningDestination.phone);
    });
  });

  test('#494 AC-12: on the web there are no background warnings', () {
    final inputs = StartupHarness(isWeb: true).inputs;
    final ports = _createFrom(inputs).backgroundWarnings;

    expect(ports.permission, isA<NoBackgroundWarnings>());
    expect(ports.scheduler, isA<NoBackgroundWarnings>());
    expect(ports.testSender, isA<NoBackgroundWarnings>());
    expect(ports.destination, WarningDestination.none);
  });
}
