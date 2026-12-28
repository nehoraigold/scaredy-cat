import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/preference_store_failure.dart';

import '../fakes/scare_at.dart';
import 'screen_wake_keeper_rig.dart';

void main() {
  late ScreenWakeKeeperRig rig;

  setUp(() => rig = ScreenWakeKeeperRig());

  test('E-1: ticks every second while held make no more calls', () async {
    await rig.startOn();

    rig.playback.playThrough([for (var s = 1; s < 30; s++) seconds(s)]);

    expect(rig.wakeLock.calls, [true]);
  });

  test('E-2: hidden releases, shown while playing holds again', () async {
    await rig.startOn();
    rig.playback.controller.start();

    rig.visibility.hide();
    rig.visibility.show();

    expect(rig.wakeLock.calls, [true, false, true]);
  });

  test('E-2: hidden or shown while paused makes no call', () async {
    await rig.startOn();
    rig.playback.playThrough([seconds(5)]);
    rig.playback.controller.pause();
    rig.wakeLock.calls.clear();

    rig.visibility.hide();
    rig.visibility.show();

    expect(rig.wakeLock.calls, isEmpty);
  });

  test('E-3: held from time 0, released when paused on a scare', () async {
    await rig.startOn();
    rig.playback.controller.start();
    expect(rig.wakeLock.isHeld, isTrue);

    rig.playback.clock.tickAt(ScreenWakeKeeperRig.scareTimes.first);
    rig.playback.controller.pause();

    expect(rig.wakeLock.calls, [true, false]);
  });

  test('E-3: released when the movie finishes at its last scare', () async {
    final keeperRig = ScreenWakeKeeperRig.endingAtLastScare();
    await keeperRig.startOn();

    keeperRig.playback.playThrough([ScreenWakeKeeperRig.scareTimes.last]);

    expect(keeperRig.wakeLock.calls, [true, false]);
  });

  test('E-4: a failed save while playing reverts and releases', () async {
    rig
      ..start()
      ..playback.controller.start()
      ..store.failWrites = true;

    await expectLater(
      rig.preference.choose(value: true),
      throwsA(isA<PreferenceWriteFailure>()),
    );

    expect(rig.preference.isOn, isFalse);
    expect(rig.wakeLock.calls, [true, false]);
  });

  test('E-5: a failed read never takes the lock', () async {
    rig.store.failReads = true;
    rig
      ..start()
      ..playback.controller.start();

    await rig.preference.load();

    expect(rig.wakeLock.calls, isEmpty);
  });

  test('E-6: rapid toggling alternates with no duplicates', () async {
    rig
      ..start()
      ..playback.controller.start();

    await rig.preference.choose(value: true);
    await rig.preference.choose(value: false);
    await rig.preference.choose(value: true);

    expect(rig.preference.isOn, isTrue);
    expect(rig.wakeLock.calls, [true, false, true]);
  });

  test('E-7: dispose releases a held lock and stops listening', () async {
    final keeper = await rig.startOn();
    rig.playback.controller.start();

    keeper
      ..dispose()
      ..dispose();
    rig.playback.controller.pause();
    rig.playback.controller.start();

    expect(rig.wakeLock.calls, [true, false]);
    expect(rig.visibility.isDisposed, isTrue);
  });

  test('E-7: dispose with no lock held makes no call', () {
    rig.start().dispose();

    expect(rig.wakeLock.calls, isEmpty);
  });
}
