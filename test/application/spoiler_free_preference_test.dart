import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/domain/spoilers/scare_visibility.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

import '../fakes/gated_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';

/// The key every version saves under. Spelled out, so renaming the constant
/// fails here instead of losing viewers' choices.
const _key = 'spoiler_free';

SpoilerFreePreference _preference(PreferenceStore store) {
  final preference = SpoilerFreePreference(store);
  addTearDown(preference.dispose);
  return preference;
}

/// Every visibility [preference] notifies its listeners of, in order.
List<ScareVisibility> _record(SpoilerFreePreference preference) {
  final seen = <ScareVisibility>[];
  preference.addListener(() => seen.add(preference.visibility));
  return seen;
}

void _expectOn(SpoilerFreePreference preference) {
  expect(preference.isOn, isTrue);
  expect(preference.visibility, ScareVisibility.spoilerFree);
}

void _expectOff(SpoilerFreePreference preference) {
  expect(preference.isOn, isFalse);
  expect(preference.visibility, ScareVisibility.everything);
}

void main() {
  test('#523 AC-1: never chosen means on, before and after the read, and '
      'saves nothing', () async {
    final store = InMemoryPreferenceStore();
    final preference = _preference(store);
    final seen = _record(preference);
    _expectOn(preference);

    await preference.load();

    _expectOn(preference);
    expect(seen, isEmpty);
    expect(store.containsKey(_key), isFalse);
  });

  for (final (stored, expectStored, notified) in [
    (false, _expectOff, [ScareVisibility.everything]),
    (true, _expectOn, <ScareVisibility>[]),
  ]) {
    test('#422 AC-3, #523 AC-2: with $stored saved, it is on until the read '
        'ends, then follows it', () async {
      final store = GatedPreferenceStore();
      final preference = _preference(store);
      final seen = _record(preference);

      final load = preference.load();
      _expectOn(preference);
      expect(seen, isEmpty);

      store.pendingReads.single.complete(stored);
      await load;
      expectStored(preference);
      expect(seen, notified);
    });
  }

  test('#422 AC-4, #523 AC-3: a failed read means on, and keeps a saved '
      'off', () async {
    final store = InMemoryPreferenceStore({_key: false})..failReads = true;
    final preference = _preference(store);
    final seen = _record(preference);

    await preference.load();

    _expectOn(preference);
    expect(seen, isEmpty);
    store.failReads = false;
    expect(await store.readBool(_key), isFalse);
  });

  test('#523 AC-4: never chosen, a failed save of off brings on back, saves '
      'nothing and rethrows', () async {
    final store = InMemoryPreferenceStore();
    final preference = _preference(store);
    await preference.load();
    store.failWrites = true;

    await expectLater(
      preference.choose(value: false),
      throwsA(isA<PreferenceWriteFailure>()),
    );

    _expectOn(preference);
    expect(store.containsKey(_key), isFalse);
  });

  for (final chosen in [true, false]) {
    test('#422 AC-5: choosing $chosen before the read ends applies at once '
        'and beats the stored ${!chosen}', () async {
      final store = GatedPreferenceStore();
      final preference = _preference(store);
      final expectChosen = chosen ? _expectOn : _expectOff;
      final load = preference.load();

      final choose = preference.choose(value: chosen);
      expectChosen(preference);

      store.pendingReads.single.complete(!chosen);
      store.pendingWrites.single.complete();
      await Future.wait([load, choose]);
      expectChosen(preference);
    });
  }

  test('#523 AC-5: choosing off before a read that finds nothing stays '
      'off', () async {
    final store = GatedPreferenceStore();
    final preference = _preference(store);
    final load = preference.load();

    final choose = preference.choose(value: false);
    store.pendingReads.single.complete(null);
    store.pendingWrites.single.complete();
    await Future.wait([load, choose]);

    _expectOff(preference);
  });

  test('#422 AC-6: a choice applies before its write ends', () async {
    final store = GatedPreferenceStore();
    final preference = _preference(store);

    final choose = preference.choose(value: false);

    _expectOff(preference);
    expect(store.written, [false]);
    store.pendingWrites.single.complete();
    await choose;
    _expectOff(preference);
  });

  test('#422 AC-6: on and off are both stored under spoiler_free', () async {
    final store = InMemoryPreferenceStore();
    final preference = _preference(store);

    await preference.choose(value: true);
    expect(await store.readBool(_key), isTrue);

    await preference.choose(value: false);
    expect(await store.readBool(_key), isFalse);
  });

  test('#422 AC-6: a failed write brings the old value back and '
      'rethrows', () async {
    final store = InMemoryPreferenceStore({_key: false});
    final preference = _preference(store);
    await preference.load();
    store.failWrites = true;

    await expectLater(
      preference.choose(value: true),
      throwsA(isA<PreferenceWriteFailure>()),
    );

    _expectOff(preference);
  });

  test('#422 AC-6: an older failed write never reverts a newer '
      'choice', () async {
    final store = GatedPreferenceStore();
    final preference = _preference(store);
    final older = preference.choose(value: true);
    final newer = preference.choose(value: false);

    store.failWrite(0);
    await expectLater(older, throwsA(isA<PreferenceWriteFailure>()));
    store.pendingWrites.last.complete();
    await newer;

    _expectOff(preference);
  });

  test('#422 AC-7: a read that ends after dispose throws nothing', () async {
    final store = GatedPreferenceStore();
    final preference = SpoilerFreePreference(store);
    preference.addListener(() {});
    final load = preference.load();

    preference.dispose();
    store.pendingReads.single.complete(null);

    await expectLater(load, completes);
  });
}
