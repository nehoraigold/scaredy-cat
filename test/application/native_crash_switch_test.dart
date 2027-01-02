import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/diagnostics/crash_cutoff.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/data/diagnostics/android_crash_source.dart';
import 'package:scaredy_cat/data/diagnostics/native_crash_report_builder.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';

import '../fakes/fake_crash_channel.dart';
import '../fakes/fake_wall_clock.dart';
import '../fakes/held_read_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';
import 'crash_reports_rig.dart';

const _minute = Duration(minutes: 1);

/// One run over [store] that asks the real Android source for crashes.
Future<CrashReportsRig> _runOnAndroid(
  InMemoryPreferenceStore store,
  FakeWallClock wallClock,
) async {
  final rig = CrashReportsRig(
    store,
    wallClock: wallClock,
    crashSource: AndroidCrashSource(
      const NativeCrashReportBuilder(
        platform: 'android',
        build: BuildInfo.unknown,
      ),
      store,
    ),
  );
  await pumpEventQueue();
  return rig;
}

void main() {
  test('#544 AC-4: while off a crash is neither queued nor saved, and turning '
      'it on does not send it', () async {
    final rig = await CrashReportsRig.started(savedReports([], isOn: false));
    rig.wallClock.advance(_minute);

    await rig.crash('signal 11');
    expect(rig.queue.unsent, isEmpty);
    expect(await rig.savedQueue(), isNull);

    await rig.turn(on: true);
    expect(rig.sender.requests, isEmpty);
  });

  test('#544 AC-5: a crash Android remembers from while it was off is not '
      'sent after it is turned on and the app restarts', () async {
    final wallClock = FakeWallClock();
    final store = savedReports([], isOn: false);
    FakeCrashChannel.start().answer = [
      androidCrash(wallClock.current.subtract(_minute), signal: 11),
    ];
    final off = await _runOnAndroid(store, wallClock);
    await off.turn(on: true);
    off.close();

    final on = await _runOnAndroid(store, wallClock);

    expect(off.sender.requests, isEmpty);
    expect(on.sender.requests, isEmpty);
  });

  test('#544 AC-6: a crash from an earlier run that was off is dropped, even '
      'when it arrives after turning it on', () async {
    final wallClock = FakeWallClock();
    final store = savedReports([], isOn: false);
    (await CrashReportsRig.started(store, wallClock)).close();
    wallClock.advance(_minute);
    final crashedAt = wallClock.current;
    wallClock.advance(_minute);
    final next = await CrashReportsRig.started(store, wallClock);

    await next.turn(on: true);
    await next.crash('signal 11', notBefore: crashedAt);

    expect(next.sender.requests, isEmpty);
  });

  test('#563 AC-1: a launch while off rules out earlier crashes in later runs, '
      'even when turning it on saved no cutoff', () async {
    final wallClock = FakeWallClock();
    final store = savedReports([], isOn: false);
    final crashedAt = wallClock.current;
    wallClock.advance(_minute);
    (await CrashReportsRig.started(store, wallClock)).close();
    // Saved without the recorder, as when the cutoff's own save is lost.
    await store.writeBool(CrashReportsPreference.key, value: true);
    wallClock.advance(_minute);
    final next = await CrashReportsRig.started(store, wallClock);

    await next.crash('signal 6', notBefore: crashedAt);
    await next.crash('signal 11');

    expect(next.sender.sentNames, [
      ['signal 11'],
    ]);
  });

  test('#544 AC-7: after turning it off and on, only crashes from after that '
      'are sent', () async {
    final rig = await CrashReportsRig.started();
    await rig.turn(on: false);
    rig.wallClock.advance(_minute);
    await rig.turn(on: true);
    final turnedOnAt = rig.wallClock.current;

    await rig.crash('signal 6', notBefore: turnedOnAt.subtract(_minute));
    await rig.crash('signal 11', notBefore: turnedOnAt.add(_minute));

    expect(rig.sender.sentNames, [
      ['signal 11'],
    ]);
  });

  test('#544 AC-8: turning it off deletes an unsent crash for good', () async {
    final store = InMemoryPreferenceStore();
    final rig = await CrashReportsRig.started(store);
    rig.sender.accepts = false;
    await rig.crash('signal 11');
    expect(await rig.savedQueue(), isNotNull);

    await rig.turn(on: false);
    expect(await rig.savedQueue(), isNull);

    rig.sender
      ..requests.clear()
      ..accepts = true;
    await rig.turn(on: true);
    rig.close();
    final next = await CrashReportsRig.started(store);

    expect(rig.sender.requests, isEmpty);
    expect(next.sender.requests, isEmpty);
  });

  test('#544 AC-9: after a failed read of the switch a crash is not sent, nor '
      'an earlier one once it is turned on', () async {
    final rig = await CrashReportsRig.started(
      InMemoryPreferenceStore()..failingReads.add(CrashReportsPreference.key),
    );
    final beforeTurningOn = rig.wallClock.current;
    await rig.crash('signal 6');
    expect(rig.queue.unsent, isEmpty);

    rig.wallClock.advance(_minute);
    await rig.turn(on: true);
    await rig.crash('signal 11', notBefore: beforeTurningOn);

    expect(rig.sender.requests, isEmpty);
  });

  for (final heldKey in [CrashReportsPreference.key, CrashCutoff.key]) {
    group('#544 AC-10: while the read of $heldKey is pending,', () {
      late HeldReadPreferenceStore store;
      late CrashReportsRig rig;

      setUp(() async {
        store = HeldReadPreferenceStore(heldKey, {
          CrashReportsPreference.key: true,
          CrashCutoff.key: 0,
        });
        rig = await CrashReportsRig.started(store);
        rig.wallClock.advance(_minute);
      });

      test('a tap that turns it off wins', () async {
        await rig.turn(on: false);
        store.release();
        await pumpEventQueue();
        await rig.crash('signal 11');

        expect(rig.preference.isOn, isFalse);
        expect(rig.sender.requests, isEmpty);
      });

      test('turning it off and on drops crashes from before', () async {
        await rig.turn(on: false);
        await rig.turn(on: true);
        final turnedOnAt = rig.wallClock.current;
        store.release();
        await pumpEventQueue();

        await rig.crash('signal 6', notBefore: turnedOnAt.subtract(_minute));
        await rig.crash('signal 11', notBefore: turnedOnAt);

        expect(rig.sender.sentNames, [
          ['signal 11'],
        ]);
      });
    });
  }
}
