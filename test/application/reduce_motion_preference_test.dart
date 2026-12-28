import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/reduce_motion_preference.dart';
import 'package:scaredy_cat/domain/preference_store_failure.dart';

import '../fakes/gated_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';

ReduceMotionPreference _preference(InMemoryPreferenceStore store) {
  final preference = ReduceMotionPreference(store);
  addTearDown(preference.dispose);
  return preference;
}

ReduceMotionPreference _gated(GatedPreferenceStore store) {
  final preference = ReduceMotionPreference(store);
  addTearDown(preference.dispose);
  return preference;
}

void main() {
  late InMemoryPreferenceStore store;

  setUp(() => store = InMemoryPreferenceStore());

  test(
    'AC-7: a choice is loaded by a new holder over the same store',
    () async {
      await _preference(store).choose(reduced: true);
      final reloaded = _preference(store);

      await reloaded.load();

      expect(reloaded.choice, isTrue);
      expect(await store.readBool(ReduceMotionPreference.key), isTrue);
    },
  );

  test('AC-5: choosing off stores false, not null', () async {
    await _preference(store).choose(reduced: false);

    expect(await store.readBool(ReduceMotionPreference.key), isFalse);
  });

  test('E-4: loading an empty store leaves the choice null', () async {
    final preference = _preference(store);

    await preference.load();

    expect(preference.choice, isNull);
  });

  test('E-3: a failed read keeps null and does not throw', () async {
    store.failReads = true;
    final preference = _preference(store);

    await preference.load();

    expect(preference.choice, isNull);
  });

  test('a choice applies and notifies before the write finishes', () async {
    final gated = GatedPreferenceStore();
    final preference = _gated(gated);
    var notified = 0;
    preference.addListener(() => notified++);

    final saving = preference.choose(reduced: true);

    expect(preference.choice, isTrue);
    expect(notified, 1);
    gated.pendingWrites.single.complete();
    await saving;
  });

  test('E-2: a failed write with no later choice reverts, notifies and '
      'rethrows', () async {
    store.failWrites = true;
    final preference = _preference(store);
    final seen = <bool?>[];
    preference.addListener(() => seen.add(preference.choice));

    await expectLater(
      preference.choose(reduced: true),
      throwsA(isA<PreferenceWriteFailure>()),
    );

    expect(seen, [true, null]);
    expect(preference.choice, isNull);
  });

  test('E-2: a slow failed write does not undo a newer choice', () async {
    final gated = GatedPreferenceStore();
    final preference = _gated(gated);
    final first = preference.choose(reduced: true);
    final second = preference.choose(reduced: false);

    gated.failWrite(0);
    await expectLater(first, throwsA(isA<PreferenceWriteFailure>()));
    gated.pendingWrites[1].complete();
    await second;

    expect(preference.choice, isFalse);
  });

  test('E-1: a load that finishes after a choice keeps the choice', () async {
    final gated = GatedPreferenceStore();
    final preference = _gated(gated);
    final loading = preference.load();

    final saving = preference.choose(reduced: true);
    gated.pendingWrites.single.complete();
    await saving;
    gated.pendingReads.single.complete(false);
    await loading;

    expect(preference.choice, isTrue);
  });

  test('E-10: choosing the current choice again is stable', () async {
    await store.writeBool(ReduceMotionPreference.key, value: true);
    final preference = _preference(store);
    await preference.load();
    var notified = 0;
    preference.addListener(() => notified++);

    await preference.choose(reduced: true);

    expect(preference.choice, isTrue);
    expect(notified, 0);
  });
}
