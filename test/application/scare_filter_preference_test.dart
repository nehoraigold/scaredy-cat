import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';

import '../fakes/in_memory_preference_store.dart';

const _key = ScareFilterPreference.key;

ScareFilterPreference _preference(PreferenceStore store) {
  final preference = ScareFilterPreference(store);
  addTearDown(preference.dispose);
  return preference;
}

Future<ScareFilter> _loadedValue(PreferenceStore store) async {
  final preference = _preference(store);
  await preference.load();
  return preference.value;
}

void main() {
  late InMemoryPreferenceStore store;

  setUp(() => store = InMemoryPreferenceStore());

  test('AC-1: with nothing stored it loads All scares', () async {
    expect(await _loadedValue(store), ScareFilter.all);
    expect(store.containsKey(_key), isFalse);
  });

  test('AC-2: Major only survives a restart', () async {
    await _preference(store).chooseFilter(ScareFilter.majorOnly);

    expect(await store.readBool('warn_major_only'), isTrue);
    expect(await _loadedValue(store), ScareFilter.majorOnly);
  });

  test('AC-2: All scares stores false and survives a restart', () async {
    final preference = _preference(store);
    await preference.chooseFilter(ScareFilter.majorOnly);
    await preference.chooseFilter(ScareFilter.all);

    expect(await store.readBool(_key), isFalse);
    expect(await _loadedValue(store), ScareFilter.all);
  });

  test('AC-3: a failed read means All scares', () async {
    await store.writeBool(_key, value: true);
    store.failReads = true;

    expect(await _loadedValue(store), ScareFilter.all);
  });

  test('AC-4: a failed write reverts to All scares and rethrows', () async {
    final preference = _preference(store);
    store.failWrites = true;

    await expectLater(
      preference.chooseFilter(ScareFilter.majorOnly),
      throwsA(isA<PreferenceWriteFailure>()),
    );

    expect(preference.value, ScareFilter.all);
  });

  test('a choice notifies listeners, so playback hears it', () async {
    final preference = _preference(store);
    var notified = 0;
    preference.addListener(() => notified++);

    await preference.chooseFilter(ScareFilter.majorOnly);

    expect(notified, 1);
  });

  test('saves under its own key, apart from the lead time', () {
    expect(_key, isNot('warning_lead_seconds'));
  });
}
