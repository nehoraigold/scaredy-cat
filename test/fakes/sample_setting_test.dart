import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

import 'in_memory_preference_store.dart';
import 'sample_setting.dart';

void main() {
  late InMemoryPreferenceStore store;

  setUp(() => store = InMemoryPreferenceStore());

  test('E-1: a failed read keeps the default', () async {
    store.failReads = true;
    final setting = SampleSetting(store, defaultValue: true);

    await setting.load();

    expect(setting.isOn, isTrue);
  });

  test('E-1: a never-written key keeps the default', () async {
    final setting = SampleSetting(store, defaultValue: true);

    await setting.load();

    expect(setting.isOn, isTrue);
  });

  test('a saved value is loaded by a new holder over the same store', () async {
    await SampleSetting(store).setOn(value: true);
    final reloaded = SampleSetting(store);

    await reloaded.load();

    expect(reloaded.isOn, isTrue);
  });

  test('a failed write applies, reverts and rethrows', () async {
    store.failWrites = true;
    final setting = SampleSetting(store);
    final seen = <bool>[];
    setting.addListener(() => seen.add(setting.isOn));

    await expectLater(
      setting.setOn(value: true),
      throwsA(isA<PreferenceWriteFailure>()),
    );

    expect(seen, [true, false]);
    expect(setting.isOn, isFalse);
  });
}
