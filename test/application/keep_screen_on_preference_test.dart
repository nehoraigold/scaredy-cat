import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/keep_screen_on_preference.dart';

import '../fakes/in_memory_preference_store.dart';

KeepScreenOnPreference _preference(InMemoryPreferenceStore store) {
  final preference = KeepScreenOnPreference(store);
  addTearDown(preference.dispose);
  return preference;
}

void main() {
  late InMemoryPreferenceStore store;

  setUp(() => store = InMemoryPreferenceStore());

  test('AC-2: with nothing saved it loads off, with no choice', () async {
    final preference = _preference(store);

    await preference.load();

    expect(preference.isOn, isFalse);
    expect(preference.choice, isNull);
  });

  test('AC-3: on, then off, each load in a new holder', () async {
    await _preference(store).choose(value: true);
    final afterOn = _preference(store);
    await afterOn.load();
    await afterOn.choose(value: false);
    final afterOff = _preference(store);
    await afterOff.load();

    expect(afterOn.choice, isFalse);
    expect(afterOff.isOn, isFalse);
    expect(await store.readBool(KeepScreenOnPreference.key), isFalse);
  });

  test('AC-3: a choice of on survives a restart', () async {
    await _preference(store).choose(value: true);
    final reloaded = _preference(store);

    await reloaded.load();

    expect(reloaded.isOn, isTrue);
  });

  test('E-5: a failed read stays off and does not throw', () async {
    store.failReads = true;
    final preference = _preference(store);

    await preference.load();

    expect(preference.isOn, isFalse);
  });

  test('saves under its own key, apart from Reduce motion', () async {
    await _preference(store).choose(value: true);

    expect(await store.readBool('keep_screen_on'), isTrue);
    expect(await store.readBool('reduce_motion'), isNull);
  });
}
