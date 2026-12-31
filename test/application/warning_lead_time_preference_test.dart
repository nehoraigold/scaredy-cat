import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';

import '../fakes/gated_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';

const _key = WarningLeadTimePreference.key;

WarningLeadTimePreference _preference(PreferenceStore store) {
  final preference = WarningLeadTimePreference(store);
  addTearDown(preference.dispose);
  return preference;
}

void main() {
  late InMemoryPreferenceStore store;

  setUp(() => store = InMemoryPreferenceStore());

  test('AC-2: a fresh install loads 3 s and writes nothing', () async {
    final preference = _preference(store);

    await preference.load();

    expect(preference.leadTime, WarningLeadTime.threeSeconds);
    expect(preference.value, const Duration(seconds: 3));
    expect(store.containsKey(_key), isFalse);
  });

  test('AC-3: 5 s is stored as the int 5 and survives a restart', () async {
    await _preference(store).chooseLeadTime(WarningLeadTime.fiveSeconds);
    final reloaded = _preference(store);

    await reloaded.load();

    expect(await store.readInt('warning_lead_seconds'), 5);
    expect(reloaded.leadTime, WarningLeadTime.fiveSeconds);
  });

  test('AC-4: choosing 3 s stores 3, not "no value"', () async {
    await _preference(store).chooseLeadTime(WarningLeadTime.threeSeconds);

    expect(await store.readInt(_key), 3);
  });

  test('AC-5: an unknown stored value means 3 s', () async {
    await store.writeInt(_key, value: 7);
    final preference = _preference(store);

    await preference.load();

    expect(preference.leadTime, WarningLeadTime.threeSeconds);
  });

  test('AC-5: a failed read means 3 s', () async {
    store.failReads = true;
    final preference = _preference(store);

    await preference.load();

    expect(preference.leadTime, WarningLeadTime.threeSeconds);
  });

  test('AC-6: a failed write reverts to the old lead and rethrows', () async {
    final preference = _preference(store);
    await preference.chooseLeadTime(WarningLeadTime.fiveSeconds);
    store.failWrites = true;

    await expectLater(
      preference.chooseLeadTime(WarningLeadTime.tenSeconds),
      throwsA(isA<PreferenceWriteFailure>()),
    );

    expect(preference.leadTime, WarningLeadTime.fiveSeconds);
  });

  test('AC-7: a choice made while loading wins over the load', () async {
    final gated = GatedPreferenceStore();
    final preference = _preference(gated);
    final loading = preference.load();

    final saving = preference.chooseLeadTime(WarningLeadTime.tenSeconds);
    gated.pendingWrites.single.complete();
    await saving;
    gated.pendingReads.single.complete(5);
    await loading;

    expect(preference.leadTime, WarningLeadTime.tenSeconds);
    expect(gated.written, [10]);
  });

  test('a choice notifies listeners, so playback hears it', () async {
    final preference = _preference(store);
    var notified = 0;
    preference.addListener(() => notified++);

    await preference.chooseLeadTime(WarningLeadTime.atScare);

    expect(notified, 1);
    expect(preference.value, Duration.zero);
  });

  test('AC-43: rapid choices leave the last one stored and shown', () async {
    final preference = _preference(store);

    for (final lead in [
      WarningLeadTime.tenSeconds,
      WarningLeadTime.atScare,
      WarningLeadTime.fiveSeconds,
    ]) {
      await preference.chooseLeadTime(lead);
    }

    expect(preference.leadTime, WarningLeadTime.fiveSeconds);
    expect(await store.readInt(_key), 5);
  });
}
