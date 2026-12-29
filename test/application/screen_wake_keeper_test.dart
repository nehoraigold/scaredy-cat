import 'package:flutter_test/flutter_test.dart';

import 'screen_wake_keeper_rig.dart';

void main() {
  late ScreenWakeKeeperRig rig;

  setUp(() => rig = ScreenWakeKeeperRig());

  group('AC-14: on, visible and playing holds the lock once', () {
    test('when playback starts (old AC-4)', () async {
      await rig.startOn();

      rig.playback.play();

      expect(rig.wakeLock.calls, [true]);
    });

    test('E-2: playing twice in a row holds once', () async {
      await rig.startOn();

      rig.playback
        ..play()
        ..play();

      expect(rig.wakeLock.calls, [true]);
    });
  });

  group('AC-14: leaving playing releases the lock once (old AC-5)', () {
    setUp(() async {
      await rig.startOn();
      rig.playback.play();
    });

    test('on pause', () {
      rig.playback.pause();

      expect(rig.wakeLock.calls, [true, false]);
    });

    test('on finish', () {
      rig.playback.finish();

      expect(rig.wakeLock.calls, [true, false]);
    });

    test('on a new session', () {
      rig.playback.reset();

      expect(rig.wakeLock.calls, [true, false]);
    });

    test('when the session ends after finishing (#191)', () {
      rig.playback
        ..finish()
        ..reset();

      expect(rig.wakeLock.calls, [true, false]);
    });
  });

  test('AC-14: idle or paused never holds the lock (old AC-5)', () async {
    await rig.startOn();
    rig.playback.tick();
    expect(rig.wakeLock.calls, isEmpty, reason: 'idle');
    rig.playback
      ..play()
      ..pause();
    rig.wakeLock.calls.clear();

    rig.playback.tick();
    await rig.preference.choose(value: false);
    await rig.preference.choose(value: true);

    expect(rig.wakeLock.calls, isEmpty, reason: 'paused');
  });

  test('AC-15: the keeper started during playback holds at once', () async {
    rig.playback.play();

    await rig.startOn();

    expect(rig.wakeLock.calls, [true]);
  });

  group('AC-15: a change during playback applies at once (old AC-6)', () {
    setUp(() {
      rig
        ..start()
        ..playback.play();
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
