import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';

import '../fakes/gated_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';

ReduceMotionPreference _preference(InMemoryPreferenceStore store) {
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
      await _preference(store).choose(value: true);
      final reloaded = _preference(store);

      await reloaded.load();

      expect(reloaded.choice, isTrue);
      expect(await store.readBool(ReduceMotionPreference.key), isTrue);
    },
  );

  test('AC-5: choosing off stores false, not null', () async {
    await _preference(store).choose(value: false);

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

  for (final stored in [true, false, null]) {
    test('AC-8: a stored $stored under reduce_motion loads as $stored and '
        'nothing is written', () async {
      final gated = GatedPreferenceStore();
      final preference = ReduceMotionPreference(gated);
      addTearDown(preference.dispose);

      final loading = preference.load();
      gated.pendingReads.single.complete(stored);
      await loading;

      expect(preference.choice, stored);
      expect(gated.written, isEmpty);
    });
  }

  test('AC-7: Auto after a choice leaves no value under reduce_motion, and '
      'a new holder loads null', () async {
    await _preference(store).choose(value: true);
    await _preference(store).choose(value: null);
    final reloaded = _preference(store);

    await reloaded.load();

    expect(reloaded.choice, isNull);
    expect(store.containsKey('reduce_motion'), isFalse);
  });

  test(
    'E-9 (#250): a choice saved under reduce_motion before StoredChoice still '
    'loads',
    () async {
      await store.writeBool('reduce_motion', value: true);
      final preference = _preference(store);

      await preference.load();

      expect(preference.choice, isTrue);
    },
  );
}
