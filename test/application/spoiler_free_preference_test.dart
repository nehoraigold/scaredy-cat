import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/domain/spoilers/scare_visibility.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

import '../fakes/gated_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';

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

void main() {
  for (final (stored, visibility, isOn) in [
    (null, ScareVisibility.everything, false),
    (true, ScareVisibility.spoilerFree, true),
    (false, ScareVisibility.everything, false),
  ]) {
    test('#422 AC-3: with $stored stored, it hides everything until the read '
        'ends, then notifies', () async {
      final store = GatedPreferenceStore();
      final preference = _preference(store);
      final seen = _record(preference);

      final load = preference.load();
      expect(preference.visibility, ScareVisibility.spoilerFree);
      expect(preference.isOn, isFalse);
      expect(seen, isEmpty);

      store.pendingReads.single.complete(stored);
      await load;
      expect(preference.visibility, visibility);
      expect(preference.isOn, isOn);
      expect(seen.last, visibility);
    });
  }

  test('#422 AC-4: a failed read means off and notifies', () async {
    final preference = _preference(InMemoryPreferenceStore()..failReads = true);
    final seen = _record(preference);

    await preference.load();

    expect(preference.isOn, isFalse);
    expect(preference.visibility, ScareVisibility.everything);
    expect(seen, [ScareVisibility.everything]);
  });

  for (final chosen in [true, false]) {
    test('#422 AC-5: choosing $chosen before the read ends applies at once '
        'and beats the stored ${!chosen}', () async {
      final store = GatedPreferenceStore();
      final preference = _preference(store);
      final expected = ScareVisibility.preset(isSpoilerFree: chosen);
      final load = preference.load();

      final choose = preference.choose(value: chosen);
      expect(preference.visibility, expected);

      store.pendingReads.single.complete(!chosen);
      store.pendingWrites.single.complete();
      await Future.wait([load, choose]);
      expect(preference.visibility, expected);
      expect(preference.isOn, chosen);
    });
  }

  test('#422 AC-6: a choice applies before its write ends', () async {
    final store = GatedPreferenceStore();
    final preference = _preference(store);

    final choose = preference.choose(value: true);

    expect(preference.visibility, ScareVisibility.spoilerFree);
    expect(preference.isOn, isTrue);
    expect(store.written, [true]);
    store.pendingWrites.single.complete();
    await choose;
    expect(preference.isOn, isTrue);
  });

  test('#422 AC-6: on and off are both stored under spoiler_free', () async {
    final store = InMemoryPreferenceStore();
    final preference = _preference(store);

    await preference.choose(value: true);
    expect(await store.readBool('spoiler_free'), isTrue);

    await preference.choose(value: false);
    expect(await store.readBool('spoiler_free'), isFalse);
  });

  test('#422 AC-6: a failed write brings the old value back and '
      'rethrows', () async {
    final store = InMemoryPreferenceStore();
    final preference = _preference(store);
    await preference.load();
    store.failWrites = true;

    await expectLater(
      preference.choose(value: true),
      throwsA(isA<PreferenceWriteFailure>()),
    );

    expect(preference.isOn, isFalse);
    expect(preference.visibility, ScareVisibility.everything);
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

    expect(preference.isOn, isFalse);
    expect(preference.visibility, ScareVisibility.everything);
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
