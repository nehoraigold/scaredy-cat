import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/crash_reports_preference.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

import '../fakes/gated_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';

void main() {
  for (final (stored, expected) in [
    (null, true),
    (true, true),
    (false, false),
  ]) {
    test('#543 AC-17: with $stored saved it is '
        '${expected ? 'on' : 'off'}', () async {
      final preference = CrashReportsPreference(
        InMemoryPreferenceStore({CrashReportsPreference.key: ?stored}),
      );

      expect(preference.isOn, isTrue, reason: 'the default until it is read');
      await preference.load();

      expect(preference.isOn, expected);
    });
  }

  test('#543 AC-20: a failed read shows off, tells listeners, and a later '
      'choice still counts', () async {
    final store = InMemoryPreferenceStore()..failReads = true;
    final preference = CrashReportsPreference(store);
    final shown = <bool>[];
    preference.addListener(() => shown.add(preference.isOn));

    await preference.load();
    await preference.choose(value: true);

    expect(shown, [false, true]);
    store.failReads = false;
    expect(await store.readBool('crash_reports'), isTrue);
  });

  test('#543 AC-20: after a failed read, a failed save goes back to '
      'off', () async {
    final store = InMemoryPreferenceStore()
      ..failReads = true
      ..failWrites = true;
    final preference = CrashReportsPreference(store);
    await preference.load();

    await expectLater(
      preference.choose(value: true),
      throwsA(isA<PreferenceWriteFailure>()),
    );

    expect(preference.isOn, isFalse);
  });

  for (final chosen in [true, false]) {
    for (final readFails in [true, false]) {
      test('#543 AC-21: a choice of ${chosen ? 'on' : 'off'} while the read is '
          'pending wins when it then ${readFails ? 'fails' : 'succeeds'}', () {
        final store = GatedPreferenceStore();
        final preference = CrashReportsPreference(store);
        final loading = preference.load();
        preference.choose(value: chosen).ignore();

        readFails
            ? store.pendingReads.single.completeError(
                const PreferenceReadFailure(),
              )
            : store.pendingReads.single.complete(!chosen);

        return loading.then((_) => expect(preference.isOn, chosen));
      });
    }
  }

  for (final (:saved, :failed, :ends) in [
    (saved: 0, failed: 1, ends: false),
    (saved: 1, failed: 0, ends: true),
  ]) {
    test('#557 AC-8: of taps off then on while the read is pending, the one '
        'that saved (${ends ? 'on' : 'off'}) wins over the old stored '
        'value', () async {
      final store = GatedPreferenceStore();
      final preference = CrashReportsPreference(store);
      final loading = preference.load();
      preference.choose(value: false).ignore();
      preference.choose(value: true).ignore();

      store.pendingWrites[saved].complete();
      store.failWrite(failed);
      await pumpEventQueue();
      store.pendingReads.single.complete(!ends);
      await loading;

      expect(preference.isOn, ends);
    });
  }

  test('#557 AC-9: a tap to off that saves after a newer tap to on failed '
      'ends off, as stored', () async {
    final store = GatedPreferenceStore();
    final preference = CrashReportsPreference(store);
    final loading = preference.load();
    store.pendingReads.single.complete(true);
    await loading;
    preference.choose(value: false).ignore();
    preference.choose(value: true).ignore();

    store.failWrite(1);
    await pumpEventQueue();
    store.pendingWrites[0].complete();
    await pumpEventQueue();

    expect(preference.isOn, isFalse);
  });
}
