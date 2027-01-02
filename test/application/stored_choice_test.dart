import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/preference_format.dart';
import 'package:scaredy_cat/application/settings/stored_choice.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

import '../fakes/gated_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';

const _key = 'sample_choice';

final class _SampleChoice extends StoredChoice<bool> {
  _SampleChoice(super.store) : super(key: _key, format: PreferenceFormat.onOff);

  Future<void> keepValue({required bool value}) => keep(value);
}

_SampleChoice _choice(PreferenceStore store) {
  final choice = _SampleChoice(store);
  addTearDown(choice.dispose);
  return choice;
}

/// Ends the only read, with true stored unless it [fails].
void _endRead(GatedPreferenceStore store, {required bool fails}) => fails
    ? store.pendingReads.single.completeError(const PreferenceReadFailure())
    : store.pendingReads.single.complete(true);

void main() {
  test('a choice applies and notifies before the write finishes', () async {
    final gated = GatedPreferenceStore();
    final choice = _choice(gated);
    var notified = 0;
    choice.addListener(() => notified++);

    final saving = choice.choose(value: true);

    expect(choice.choice, isTrue);
    expect(notified, 1);
    gated.pendingWrites.single.complete();
    await saving;
  });

  test('a choice is written under its key', () async {
    final store = InMemoryPreferenceStore();

    await _choice(store).choose(value: false);

    expect(await store.readBool(_key), isFalse);
  });

  test('a failed write with no later choice reverts, notifies and '
      'rethrows', () async {
    final store = InMemoryPreferenceStore()..failWrites = true;
    final choice = _choice(store);
    final seen = <bool?>[];
    choice.addListener(() => seen.add(choice.choice));

    await expectLater(
      choice.choose(value: true),
      throwsA(isA<PreferenceWriteFailure>()),
    );

    expect(seen, [true, null]);
    expect(choice.choice, isNull);
  });

  test('E-6: a slow failed write does not undo a newer choice', () async {
    final gated = GatedPreferenceStore();
    final choice = _choice(gated);
    final first = choice.choose(value: true);
    final second = choice.choose(value: false);

    gated.failWrite(0);
    await expectLater(first, throwsA(isA<PreferenceWriteFailure>()));
    gated.pendingWrites[1].complete();
    await second;

    expect(choice.choice, isFalse);
  });

  test('E-5: a load that finishes after a choice keeps the choice', () async {
    final gated = GatedPreferenceStore();
    final choice = _choice(gated);
    final loading = choice.load();

    final saving = choice.choose(value: true);
    gated.pendingWrites.single.complete();
    await saving;
    gated.pendingReads.single.complete(false);
    await loading;

    expect(choice.choice, isTrue);
  });

  test('AC-24: choosing null applies and notifies, then removes the '
      'key', () async {
    final gated = GatedPreferenceStore();
    final choice = _choice(gated);
    final first = choice.choose(value: true);
    gated.pendingWrites.single.complete();
    await first;
    var notified = 0;
    choice.addListener(() => notified++);

    final saving = choice.choose(value: null);

    expect(choice.choice, isNull);
    expect(notified, 1);
    expect(gated.written, [true, null]);
    gated.pendingWrites.last.complete();
    await saving;
  });

  test('AC-24: true and false are written, null leaves no value', () async {
    final store = InMemoryPreferenceStore();
    final choice = _choice(store);

    await choice.choose(value: true);
    expect(await store.readBool(_key), isTrue);
    await choice.choose(value: false);
    expect(await store.readBool(_key), isFalse);
    await choice.choose(value: null);
    expect(store.containsKey(_key), isFalse);
  });

  test('AC-24: a failed remove reverts to the previous choice', () async {
    final store = InMemoryPreferenceStore();
    final choice = _choice(store);
    await choice.choose(value: false);
    store.failWrites = true;

    await expectLater(
      choice.choose(value: null),
      throwsA(isA<PreferenceWriteFailure>()),
    );

    expect(choice.choice, isFalse);
  });

  test('AC-24: a slow failed remove does not undo a newer choice', () async {
    final gated = GatedPreferenceStore();
    final choice = _choice(gated);
    final first = choice.choose(value: null);
    final second = choice.choose(value: true);

    gated.failWrite(0);
    await expectLater(first, throwsA(isA<PreferenceWriteFailure>()));
    gated.pendingWrites[1].complete();
    await second;

    expect(choice.choice, isTrue);
  });

  test('choosing the current choice again is stable', () async {
    final store = InMemoryPreferenceStore();
    await store.writeBool(_key, value: true);
    final choice = _choice(store);
    await choice.load();
    var notified = 0;
    choice.addListener(() => notified++);

    await choice.choose(value: true);

    expect(choice.choice, isTrue);
    expect(notified, 0);
  });

  for (final readFails in [false, true]) {
    final outcome = readFails ? 'fails' : 'returns a value';

    test('#557 AC-10: after a failed save, a read that then $outcome '
        '${readFails ? 'changes nothing' : 'applies it'}', () async {
      final gated = GatedPreferenceStore();
      final choice = _choice(gated);
      final loading = choice.load();
      choice.choose(value: false).ignore();
      gated.failWrite(0);
      await pumpEventQueue();
      expect(choice.choice, isNull);
      final seen = <bool?>[];
      choice.addListener(() => seen.add(choice.choice));

      _endRead(gated, fails: readFails);
      await loading;

      expect(choice.choice, readFails ? isNull : isTrue);
      expect(seen, readFails ? isEmpty : [true]);
    });

    test('#557 AC-11: a kept value that failed to save still applies when the '
        'read then $outcome', () async {
      final gated = GatedPreferenceStore();
      final choice = _choice(gated);
      final loading = choice.load();
      final keeping = choice.keepValue(value: false);
      gated.failWrite(0);
      await keeping;

      _endRead(gated, fails: readFails);
      await loading;

      expect(choice.choice, isFalse);
    });
  }
}
