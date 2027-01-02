import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/diagnostics/settings_usage.dart';
import 'package:scaredy_cat/application/playback/back_skip_preference.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';
import 'package:scaredy_cat/domain/diagnostics/diagnostic_kind.dart';
import 'package:scaredy_cat/domain/diagnostics/usage_event.dart';
import 'package:scaredy_cat/domain/playback/skip_amount.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

import '../fakes/gated_preference_store.dart';
import '../fakes/in_memory_preference_store.dart';

const _key = ReduceMotionPreference.key;

void main() {
  late List<UsageEvent> events;

  setUp(() => events = []);

  ReduceMotionPreference followed(PreferenceStore store) {
    final setting = ReduceMotionPreference(store);
    final usage = SettingsUsage([setting])..onEvent = events.add;
    addTearDown(usage.dispose);
    return setting;
  }

  for (final value in [true, null]) {
    test('a saved choice of $value is one event with the key', () async {
      await followed(InMemoryPreferenceStore()).choose(value: value);

      expect(events.single.kind, DiagnosticKind.setting);
      expect(events.single.name, _key);
    });

    test('#536 AC-16: a choice of $value that fails to save is no '
        'event', () async {
      final setting = followed(InMemoryPreferenceStore()..failWrites = true);

      await expectLater(
        setting.choose(value: value),
        throwsA(isA<PreferenceWriteFailure>()),
      );

      expect(events, isEmpty);
    });
  }

  test('#536 AC-16: of two quick choices, only the one that saves is an '
      'event', () async {
    final store = GatedPreferenceStore();
    final setting = followed(store);
    setting.choose(value: true).ignore();
    final second = setting.choose(value: false);

    store.failWrite(0);
    await pumpEventQueue();
    expect(events, isEmpty);
    store.pendingWrites[1].complete();
    await second;

    expect(events, hasLength(1));
  });

  test('a stored choice that is read is no event', () async {
    await followed(InMemoryPreferenceStore({_key: true})).load();

    expect(events, isEmpty);
  });

  test('a kept choice, which is no setting, is no event', () async {
    final amount = BackSkipPreference(InMemoryPreferenceStore());
    SettingsUsage([amount]).onEvent = events.add;

    await amount.chooseAmount(SkipAmount.thirtySeconds);

    expect(events, isEmpty);
  });

  test('a choice saved after it is disposed is no event', () async {
    final store = GatedPreferenceStore();
    final setting = ReduceMotionPreference(store);
    final usage = SettingsUsage([setting])..onEvent = events.add;
    final saving = setting.choose(value: true);

    usage.dispose();
    store.pendingWrites.single.complete();
    await saving;

    expect(events, isEmpty);
  });
}
