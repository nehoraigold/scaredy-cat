import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

import 'screen_wake_keeper_rig.dart';

void main() {
  late ScreenWakeKeeperRig rig;

  setUp(() => rig = ScreenWakeKeeperRig());

  test('AC-16: ticks every second while held make no more calls', () async {
    await rig.startOn();
    rig.playback.play();

    for (var s = 1; s < 30; s++) {
      rig.playback.tick();
    }

    expect(rig.wakeLock.calls, [true]);
  });

  test('AC-17: hidden releases, shown while playing holds again', () async {
    await rig.startOn();
    rig.playback.play();

    rig.visibility.hide();
    rig.visibility.show();

    expect(rig.wakeLock.calls, [true, false, true]);
  });

  test('AC-17: hidden or shown while paused makes no call', () async {
    await rig.startOn();
    rig.playback
      ..play()
      ..pause();
    rig.wakeLock.calls.clear();

    rig.visibility.hide();
    rig.visibility.show();

    expect(rig.wakeLock.calls, isEmpty);
  });

  test('AC-18: a failed save while playing reverts and releases', () async {
    rig
      ..start()
      ..playback.play()
      ..store.failWrites = true;

    await expectLater(
      rig.preference.choose(value: true),
      throwsA(isA<PreferenceWriteFailure>()),
    );

    expect(rig.preference.isOn, isFalse);
    expect(rig.wakeLock.calls, [true, false]);
  });

  test('AC-18: a failed read never takes the lock', () async {
    rig.store.failReads = true;
    rig
      ..start()
      ..playback.play();

    await rig.preference.load();

    expect(rig.wakeLock.calls, isEmpty);
  });

  test('AC-19: rapid toggling alternates with no duplicates', () async {
    rig
      ..start()
      ..playback.play();

    await rig.preference.choose(value: true);
    await rig.preference.choose(value: false);
    await rig.preference.choose(value: true);

    expect(rig.preference.isOn, isTrue);
    expect(rig.wakeLock.calls, [true, false, true]);
  });

  test('AC-20: dispose releases a held lock and stops listening', () async {
    final keeper = await rig.startOn();
    rig.playback.play();

    keeper
      ..dispose()
      ..dispose();

    expect(rig.wakeLock.calls, [true, false]);
    expect(rig.playback.isListenedTo, isFalse);
    expect(rig.visibility.isDisposed, isTrue);
  });

  test('AC-20: dispose with no lock held makes no call', () {
    rig.start().dispose();

    expect(rig.wakeLock.calls, isEmpty);
  });

  test('E-4: after dispose, playback changes make no call', () async {
    (await rig.startOn()).dispose();

    rig.playback
      ..play()
      ..finish()
      ..tick();

    expect(rig.wakeLock.calls, isEmpty);
  });
}
