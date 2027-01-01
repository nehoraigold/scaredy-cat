import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/diagnostics/crash_cutoff.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';

import '../fakes/fake_wall_clock.dart';
import '../fakes/gated_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';
import '../fakes/report_builder.dart';
import '../fakes/report_capture.dart';

const _minute = Duration(minutes: 1);
const _millisecond = Duration(milliseconds: 1);

void main() {
  late FakeWallClock wallClock;

  setUp(() => wallClock = FakeWallClock());

  CrashCutoff over(PreferenceStore store) =>
      CrashCutoff(store, now: wallClock.call);

  Future<CrashCutoff> loadedFrom(PreferenceStore store) async {
    final cutoff = over(store);
    await cutoff.load();
    return cutoff;
  }

  bool allowsAt(CrashCutoff cutoff, DateTime time) =>
      cutoff.allows(buildCrash(notBefore: time));

  /// Checks that [cutoff] lets through what happened at [time] or later.
  void expectCutoffAt(CrashCutoff cutoff, DateTime time) {
    expect(allowsAt(cutoff, time.subtract(_millisecond)), isFalse);
    expect(allowsAt(cutoff, time), isTrue);
    expect(allowsAt(cutoff, time.add(_millisecond)), isTrue);
  }

  test('#544 AC-13: with nothing saved every crash is allowed', () async {
    final cutoff = await loadedFrom(InMemoryPreferenceStore());

    expect(allowsAt(cutoff, DateTime.utc(1970)), isTrue);
  });

  test('#544 AC-13, AC-15: a cutoff survives a restart, and allows crashes '
      'from that moment on', () async {
    final store = InMemoryPreferenceStore();
    final movedAt = wallClock.current;
    over(store).moveToNow();
    await pumpEventQueue();
    wallClock.advance(_minute);

    expectCutoffAt(await loadedFrom(store), movedAt);
  });

  test(
    '#544 AC-14: a saved cutoff that cannot be read counts as now',
    () async {
      final store = InMemoryPreferenceStore({CrashCutoff.key: 0})
        ..failingReads.add(CrashCutoff.key);

      expectCutoffAt(await loadedFrom(store), wallClock.current);
    },
  );

  test('#544 AC-15: moving it before loading wins over the saved '
      'one', () async {
    final cutoff = over(InMemoryPreferenceStore({CrashCutoff.key: 0}))
      ..moveToNow();

    await cutoff.load();

    expectCutoffAt(cutoff, wallClock.current);
  });

  test('#544 AC-15: moving it while loading wins over the saved one', () async {
    final store = GatedPreferenceStore();
    final cutoff = over(store);
    final loading = cutoff.load();

    cutoff.moveToNow();
    store.pendingReads.single.complete(0);
    await loading;

    expectCutoffAt(cutoff, wallClock.current);
  });

  test('#544 AC-15: after quick moves during slow saves, the newest is saved '
      'last', () async {
    final store = GatedPreferenceStore();
    final cutoff = over(store);
    for (var move = 0; move < 3; move++) {
      wallClock.advance(_minute);
      cutoff.moveToNow();
    }
    expect(store.pendingWrites, hasLength(1));

    store.pendingWrites.single.complete();
    await pumpEventQueue();

    expect(store.written, hasLength(2));
    final saved = InMemoryPreferenceStore({
      CrashCutoff.key: store.written.last!,
    });
    expectCutoffAt(await loadedFrom(saved), wallClock.current);
  });

  test('#544 AC-15: a failed save is not reported, and this run keeps the new '
      'cutoff', () async {
    final reported = captureReports();
    final cutoff = over(InMemoryPreferenceStore()..failWrites = true)
      ..moveToNow();
    await pumpEventQueue();

    expect(reported, isEmpty);
    expectCutoffAt(cutoff, wallClock.current);
  });
}
