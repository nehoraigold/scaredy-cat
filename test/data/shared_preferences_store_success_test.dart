import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/storage/shared_preferences_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';

import '../fakes/use_shared_preferences_platform.dart';

void main() {
  for (final isWeb in [true, false]) {
    group('AC-13: over a working platform (isWeb: $isWeb)', () {
      // A new store over the installed platform, as after an app restart.
      SharedPreferencesStore newStore() =>
          SharedPreferencesStore(SharedPreferencesAsync(), isWeb: isWeb);

      setUp(
        () => useSharedPreferencesPlatform(
          InMemorySharedPreferencesAsync.empty(),
        ),
      );

      for (final value in [true, false]) {
        test('$value written by one store is read by a new one', () async {
          await newStore().writeBool('k', value: value);

          expect(await newStore().readBool('k'), value);
        });
      }

      test('an unwritten key reads as null', () async {
        expect(await newStore().readBool('missing'), isNull);
      });

      test(
        'AC-8 (#72): an int written by one store is read by a new one',
        () async {
          await newStore().writeInt('n', value: 5);

          expect(await newStore().readInt('n'), 5);
        },
      );

      test('AC-8 (#72): an unwritten int key reads as null', () async {
        expect(await newStore().readInt('missing'), isNull);
      });

      test('#355 AC-15: a string written by one store is read by a new '
          'one', () async {
        await newStore().writeString('s', value: 'feltOnWatch');

        expect(await newStore().readString('s'), 'feltOnWatch');
      });

      test('#355 AC-15: an unwritten string key reads as null', () async {
        expect(await newStore().readString('missing'), isNull);
      });

      test('AC-25: a removed key reads as null in a new store', () async {
        await newStore().writeBool('k', value: true);

        await newStore().remove('k');

        expect(await newStore().readBool('k'), isNull);
      });

      test('AC-25: removing a key that was never written succeeds', () async {
        await newStore().remove('missing');

        expect(await newStore().readBool('missing'), isNull);
      });
    });
  }
}
