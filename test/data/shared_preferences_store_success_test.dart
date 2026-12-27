import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/shared_preferences_store.dart';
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
    });
  }
}
