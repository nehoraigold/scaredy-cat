import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/reduce_motion_preference.dart';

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
