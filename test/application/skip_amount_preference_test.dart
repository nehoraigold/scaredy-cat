import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/back_skip_preference.dart';
import 'package:scaredy_cat/application/playback/forward_skip_preference.dart';
import 'package:scaredy_cat/application/playback/skip_amount_preference.dart';
import 'package:scaredy_cat/domain/playback/skip_amount.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';

import '../fakes/gated_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';

typedef _Create = SkipAmountPreference Function(PreferenceStore store);

const _arrows = <(_Create, String, String)>[
  (BackSkipPreference.new, 'skip_back_amount', 'skip_forward_amount'),
  (ForwardSkipPreference.new, 'skip_forward_amount', 'skip_back_amount'),
];

SkipAmountPreference _of(_Create create, PreferenceStore store) {
  final preference = create(store);
  addTearDown(preference.dispose);
  return preference;
}

Future<SkipAmountPreference> _loaded(
  _Create create,
  PreferenceStore store,
) async {
  final preference = _of(create, store);
  await preference.load();
  return preference;
}

void main() {
  late InMemoryPreferenceStore store;

  setUp(() => store = InMemoryPreferenceStore());

  for (final (create, key, otherKey) in _arrows) {
    group(key, () {
      for (final amount in SkipAmount.values) {
        test('#403 AC-12: ${amount.name} survives a restart under its own '
            'key', () async {
          await (await _loaded(create, store)).chooseAmount(amount);

          expect((await _loaded(create, store)).amount, amount);
          expect(await store.readString(key), amount.name);
          expect(store.containsKey(otherKey), isFalse);
        });
      }

      test('#403 AC-13: is 5 with nothing or an unknown name saved', () async {
        expect((await _loaded(create, store)).amount, SkipAmount.fiveSeconds);

        await store.writeString(key, value: 'tenSeconds');
        expect((await _loaded(create, store)).amount, SkipAmount.fiveSeconds);
      });

      test('#403 AC-13: is 5 when its read fails, whatever is saved, and a '
          "failed read of the other arrow's key changes nothing", () async {
        await store.writeString(key, value: SkipAmount.thirtySeconds.name);

        store.failingReads.add(otherKey);
        expect((await _loaded(create, store)).amount, SkipAmount.thirtySeconds);
        store.failingReads.add(key);
        expect((await _loaded(create, store)).amount, SkipAmount.fiveSeconds);
      });

      test('#403 AC-13: a choice made while loading wins', () async {
        final gated = GatedPreferenceStore();
        final preference = _of(create, gated);
        final loading = preference.load();

        final saving = preference.chooseAmount(SkipAmount.fifteenSeconds);
        gated.pendingReads.single.complete(SkipAmount.thirtySeconds.name);
        await loading;

        expect(preference.amount, SkipAmount.fifteenSeconds);
        gated.pendingWrites.single.complete();
        await saving;
      });

      for (final stillFails in [true, false]) {
        test('#403 AC-14, AC-15: a choice that fails to save applies, and so '
            'does going back to the saved one when saving fails: '
            '$stillFails', () async {
          await store.writeString(key, value: SkipAmount.fifteenSeconds.name);
          final preference = await _loaded(create, store);
          final shown = <SkipAmount>[];
          preference.addListener(() => shown.add(preference.amount));

          store.failWrites = true;
          await preference.chooseAmount(SkipAmount.thirtySeconds);
          expect(shown, [SkipAmount.thirtySeconds]);
          expect(await store.readString(key), SkipAmount.fifteenSeconds.name);

          store.failWrites = stillFails;
          await preference.chooseAmount(SkipAmount.fifteenSeconds);
          expect(shown, [SkipAmount.thirtySeconds, SkipAmount.fifteenSeconds]);
        });
      }

      test(
        '#403 AC-15: a save that fails late leaves a newer choice',
        () async {
          final gated = GatedPreferenceStore();
          final preference = _of(create, gated);
          final first = preference.chooseAmount(SkipAmount.thirtySeconds);
          final second = preference.chooseAmount(SkipAmount.fifteenSeconds);

          gated.pendingWrites.last.complete();
          await second;
          gated.failWrite(0);
          await first;

          expect(preference.amount, SkipAmount.fifteenSeconds);
        },
      );
    });
  }

  test('#403 AC-14: a choice applies before its save ends', () {
    final gated = GatedPreferenceStore();
    final preference = _of(BackSkipPreference.new, gated);

    unawaited(preference.chooseAmount(SkipAmount.thirtySeconds));

    expect(preference.amount, SkipAmount.thirtySeconds);
  });
}
