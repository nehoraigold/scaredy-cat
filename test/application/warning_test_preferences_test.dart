import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings_save_status.dart';
import 'package:scaredy_cat/application/warning_test_offer_dismissal.dart';
import 'package:scaredy_cat/application/warning_test_result_preference.dart';
import 'package:scaredy_cat/domain/warning_test_result.dart';

import '../fakes/in_memory_preference_store.dart';

Future<WarningTestResultPreference> _loadedResult(
  InMemoryPreferenceStore store,
) async {
  final preference = WarningTestResultPreference(store);
  addTearDown(preference.dispose);
  await preference.load();
  return preference;
}

Future<WarningTestOfferDismissal> _loadedDismissal(
  InMemoryPreferenceStore store,
) async {
  final dismissal = WarningTestOfferDismissal(store);
  addTearDown(dismissal.dispose);
  await dismissal.load();
  return dismissal;
}

void main() {
  late InMemoryPreferenceStore store;

  setUp(() => store = InMemoryPreferenceStore());

  group('AC-13: values survive a restart', () {
    for (final result in WarningTestResult.values) {
      test(result.name, () async {
        await (await _loadedResult(store)).recordResult(result);

        expect((await _loadedResult(store)).result, result);
        expect(
          await store.readString(WarningTestResultPreference.key),
          result.name,
        );
      });
    }

    test('a dismissed offer', () async {
      await (await _loadedDismissal(store)).dismiss();

      expect((await _loadedDismissal(store)).isDismissed, isTrue);
      expect(await store.readBool(WarningTestOfferDismissal.key), isTrue);
    });
  });

  group('AC-14: not tested and not dismissed', () {
    test('with nothing saved', () async {
      expect((await _loadedResult(store)).result, WarningTestResult.notTested);
      expect((await _loadedDismissal(store)).isDismissed, isFalse);
    });

    test('with an unknown name saved', () async {
      await store.writeString(WarningTestResultPreference.key, value: 'banana');

      expect((await _loadedResult(store)).result, WarningTestResult.notTested);
    });

    test('when the read fails', () async {
      await (await _loadedResult(store))
          .recordResult(WarningTestResult.feltOnWatch);
      await (await _loadedDismissal(store)).dismiss();
      store.failReads = true;

      expect((await _loadedResult(store)).result, WarningTestResult.notTested);
      expect((await _loadedDismissal(store)).isDismissed, isFalse);
    });
  });

  test('AC-16: a failed dismiss reverts to not dismissed', () async {
    final dismissal = await _loadedDismissal(store);
    final saveStatus = SettingsSaveStatus();
    store.failWrites = true;

    await saveStatus.save(dismissal.dismiss);

    expect(dismissal.isDismissed, isFalse);
    expect(saveStatus.hasFailed, isTrue);
  });
}
