import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import 'screen_wake_keeper_rig.dart';

void main() {
  late ScreenWakeKeeperRig rig;

  setUp(() => rig = ScreenWakeKeeperRig());

  group('AC-4: on, visible and playing holds the lock once', () {
    test('when the keeper starts during playback', () async {
      rig.playback.controller.start();

      await rig.startOn();

      expect(rig.wakeLock.calls, [true]);
    });

    test('when playback starts', () async {
      await rig.startOn();

      rig.playback.controller.start();

      expect(rig.wakeLock.calls, [true]);
    });
  });

  group('AC-5: leaving playing releases the lock once', () {
    setUp(() async {
      await rig.startOn();
      rig.playback.playThrough([seconds(5)]);
    });

    test('on pause', () {
      rig.playback.controller.pause();

      expect(rig.wakeLock.calls, [true, false]);
    });

    test('on finish', () {
      rig.playback.clock.tickAt(ScreenWakeKeeperRig.runtime);

      expect(rig.wakeLock.calls, [true, false]);
    });

    test('when the session ends by itself (#191)', () {
      rig.playback.clock.tickAt(ScreenWakeKeeperRig.runtime);
      rig.playback.selection.value = null;

      expect(rig.wakeLock.calls, [true, false]);
    });

    test('when a new movie is picked', () {
      rig.playback.selection.value = movieWithScaresAt('Other', [seconds(3)]);

      expect(rig.wakeLock.calls, [true, false]);
    });
  });

  test('AC-5: idle or paused never holds the lock', () async {
    await rig.startOn();
    rig.playback.clock.tickAt(seconds(4));
    expect(rig.wakeLock.calls, isEmpty, reason: 'idle');
    rig.playback.playThrough([seconds(5)]);
    rig.playback.controller.pause();
    rig.wakeLock.calls.clear();

    rig.playback.clock.tickAt(seconds(9));
    await rig.preference.choose(value: false);
    await rig.preference.choose(value: true);

    expect(rig.wakeLock.calls, isEmpty, reason: 'paused');
  });

  group('AC-6: a change during playback applies at once', () {
    setUp(() {
      rig
        ..start()
        ..playback.controller.start();
    });

    test('turning it on holds the lock', () async {
      expect(rig.wakeLock.calls, isEmpty);

      await rig.preference.choose(value: true);

      expect(rig.wakeLock.calls, [true]);
    });

    test('turning it off releases the lock', () async {
      await rig.preference.choose(value: true);

      await rig.preference.choose(value: false);

      expect(rig.wakeLock.calls, [true, false]);
    });
  });
}
