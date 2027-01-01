import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/device/lifecycle_app_use.dart';
import 'package:scaredy_cat/data/device/lifecycle_app_visibility.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';

import 'app_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test("#494 AC-10: every port of the app is the harness's own fake", () {
    final harness = AppHarness(const []);
    final app = harness.build();

    expect(app.haptics.device, same(harness.hapticDevice));
    expect(app.haptics.jumpScareAlert, same(harness.alert));
    expect(app.haptics.tapFeedback, same(harness.tapFeedback));
    expect(app.device.screenWakeLock, same(harness.screenWakeLock));
    expect(
      app.backgroundWarnings.permission,
      same(harness.backgroundWarningPermission),
    );
    expect(
      app.backgroundWarnings.scheduler,
      same(harness.backgroundWarningScheduler),
    );
    expect(app.backgroundWarnings.testSender, same(harness.warningTestSender));
    expect(app.missedWarnings, same(harness.missedWarnings));
    expect(app.preferenceStore, same(harness.preferenceStore));
  });

  test('#494 AC-10: each factory lists what it creates', () {
    final harness = AppHarness(const []);
    final app = harness.build();

    final clock = app.playbackTimers.createClock();
    final timer = app.playbackTimers.createAutoEndTimer();
    final visibility = app.device.createAppVisibility();
    final appUse = app.device.createAppUse();

    expect(harness.createdClocks, [same(clock)]);
    expect(harness.createdAutoEndTimers, [same(timer)]);
    expect(harness.createdVisibilities, [same(visibility)]);
    expect(harness.createdAppUses, [same(appUse)]);
  });

  test('#494 AC-10: warnings arrive on the phone unless a test says '
      'otherwise', () {
    final harness = AppHarness(const []);
    expect(
      harness.build().backgroundWarnings.destination,
      WarningDestination.phone,
    );

    harness.warningDestination = WarningDestination.phoneOrWatch;
    expect(
      harness.build().backgroundWarnings.destination,
      WarningDestination.phoneOrWatch,
    );
  });

  test('#494 AC-10: with the real lifecycle, the app follows the binding', () {
    final harness = AppHarness(const [])..usesRealLifecycle = true;
    final device = harness.build().device;
    final visibility = device.createAppVisibility();
    final appUse = device.createAppUse();
    addTearDown(visibility.dispose);
    addTearDown(appUse.dispose);

    expect(visibility, isA<LifecycleAppVisibility>());
    expect(appUse, isA<LifecycleAppUse>());
    expect(harness.createdVisibilities, isEmpty);
    expect(harness.createdAppUses, isEmpty);
  });
}
