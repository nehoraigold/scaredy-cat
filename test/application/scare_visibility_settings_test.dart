import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/scare_visibility_settings.dart';
import 'package:scaredy_cat/domain/preference_store_failure.dart';

import '../fakes/in_memory_preference_store.dart';
import '../fakes/pending_preference_store.dart';

const _key = ScareVisibilitySettings.spoilerFreeKey;

void main() {
  late InMemoryPreferenceStore store;
  late ScareVisibilitySettings settings;
  late int notifications;

  ScareVisibilitySettings track(ScareVisibilitySettings created) {
    notifications = 0;
    created.addListener(() => notifications++);
    addTearDown(created.dispose);
    return created;
  }

  setUp(() {
    store = InMemoryPreferenceStore();
    settings = track(ScareVisibilitySettings(store));
  });

  test('AC-3: an empty store loads as spoiler-free with its preset', () async {
    await settings.load();

    expect(settings.isSpoilerFree, isTrue);
    expect(settings.policy.playback.description, isFalse);
    expect(notifications, 0);
  });

  test('AC-4: a stored false loads as off and notifies once', () async {
    await store.writeBool(_key, value: false);

    await settings.load();

    expect(settings.isSpoilerFree, isFalse);
    expect(settings.policy.playback.description, isTrue);
    expect(notifications, 1);
  });

  test('AC-5: a stored true loads without notifying', () async {
    await store.writeBool(_key, value: true);

    await settings.load();

    expect(settings.isSpoilerFree, isTrue);
    expect(notifications, 0);
  });

  test('AC-6: a failed read keeps spoiler-free and never throws', () async {
    store.failReads = true;

    await expectLater(settings.load(), completes);

    expect(settings.isSpoilerFree, isTrue);
  });

  test('AC-7: turning it off notifies before the write completes', () async {
    final pending = PendingPreferenceStore();
    final slow = track(ScareVisibilitySettings(pending));

    final saving = slow.setSpoilerFree(value: false);

    expect(slow.isSpoilerFree, isFalse);
    expect(notifications, 1);
    expect(pending.writtenValues, [(_key, false)]);
    pending.completeWrite();
    await expectLater(saving, completes);
  });

  test('AC-7: a completed save stores false under spoiler_free', () async {
    await settings.setSpoilerFree(value: false);

    expect(await store.readBool(_key), isFalse);
  });

  test('AC-8: a failed write restores the value, notifies again and '
      'rethrows', () async {
    store.failWrites = true;

    await expectLater(
      settings.setSpoilerFree(value: false),
      throwsA(isA<PreferenceWriteFailure>()),
    );

    expect(settings.isSpoilerFree, isTrue);
    expect(notifications, 2);
  });

  test('AC-9: the choice survives a restart over the same store', () async {
    await settings.setSpoilerFree(value: false);

    final restarted = track(ScareVisibilitySettings(store));
    await restarted.load();

    expect(restarted.isSpoilerFree, isFalse);
  });

  test('AC-51: before a pending read finishes it is spoiler-free', () async {
    final pending = PendingPreferenceStore();
    final slow = track(ScareVisibilitySettings(pending));

    final loading = slow.load();
    expect(slow.policy.playback.description, isFalse);

    pending.completeRead(false);
    await loading;
    expect(slow.policy.playback.description, isTrue);
  });
}
