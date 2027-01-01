import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/storage/preference_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';

import 'in_memory_preference_store.dart';

void main() {
  late InMemoryPreferenceStore fake;
  late PreferenceStore store;

  setUp(() {
    fake = InMemoryPreferenceStore();
    store = fake;
  });

  test(
    'AC-5: true and false round-trip, and an unwritten key is null',
    () async {
      expect(await store.readBool('k'), isNull);

      await store.writeBool('k', value: true);
      expect(await store.readBool('k'), isTrue);

      await store.writeBool('k', value: false);
      expect(await store.readBool('k'), isFalse);
    },
  );

  test('it starts with the values already saved, in its own copy', () async {
    const saved = {'k': false};
    final store = InMemoryPreferenceStore(saved);

    expect(await store.readBool('k'), isFalse);

    await store.writeBool('k', value: true);
    expect(saved, {'k': false});
  });

  test('ints round-trip, and an unwritten key is null', () async {
    expect(await store.readInt('n'), isNull);

    await store.writeInt('n', value: 10);

    expect(await store.readInt('n'), 10);
  });

  test(
    'AC-25: remove forgets a key, and removing a missing key succeeds',
    () async {
      await store.writeBool('k', value: true);

      await store.remove('k');
      await store.remove('missing');

      expect(await store.readBool('k'), isNull);
      expect(fake.containsKey('k'), isFalse);
    },
  );

  test('AC-25: failWrites makes remove throw a write failure', () async {
    fake.failWrites = true;

    await expectLater(
      store.remove('k'),
      throwsA(isA<PreferenceWriteFailure>()),
    );
  });

  test('the failure switches throw the matching failure', () async {
    fake
      ..failReads = true
      ..failWrites = true;

    await expectLater(
      store.readBool('k'),
      throwsA(isA<PreferenceReadFailure>()),
    );
    await expectLater(
      store.writeBool('k', value: true),
      throwsA(isA<PreferenceWriteFailure>()),
    );
    await expectLater(
      store.readInt('k'),
      throwsA(isA<PreferenceReadFailure>()),
    );
    await expectLater(
      store.writeInt('k', value: 3),
      throwsA(isA<PreferenceWriteFailure>()),
    );
  });
}
