import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/shared_preferences_store.dart';
import 'package:scaredy_cat/domain/preference_store_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../fakes/throwing_shared_preferences.dart';

/// A new store over whatever platform is installed, as after an app restart.
SharedPreferencesStore _newStore() =>
    SharedPreferencesStore(SharedPreferencesAsync());

void _usePlatform(SharedPreferencesAsyncPlatform platform) {
  final previous = SharedPreferencesAsyncPlatform.instance;
  SharedPreferencesAsyncPlatform.instance = platform;
  addTearDown(() => SharedPreferencesAsyncPlatform.instance = previous);
}

void main() {
  group('over a working platform', () {
    setUp(() => _usePlatform(InMemorySharedPreferencesAsync.empty()));

    for (final value in [true, false]) {
      test('AC-6: $value written by one store is read by a new one', () async {
        await _newStore().writeBool('k', value: value);

        expect(await _newStore().readBool('k'), value);
      });
    }

    test('an unwritten key reads as null', () async {
      expect(await _newStore().readBool('missing'), isNull);
    });
  });

  final exceptions = <String, Exception>{
    'PlatformException': PlatformException(code: 'broken'),
    'a generic Exception': Exception('broken'),
  };
  for (final MapEntry(key: name, value: exception) in exceptions.entries) {
    group('when the platform throws $name', () {
      setUp(() => _usePlatform(ThrowingSharedPreferences(exception)));

      test('AC-7: a read throws PreferenceReadFailure', () async {
        await expectLater(
          _newStore().readBool('k'),
          throwsA(isA<PreferenceReadFailure>()),
        );
      });

      test('AC-7: a write throws PreferenceWriteFailure', () async {
        await expectLater(
          _newStore().writeBool('k', value: true),
          throwsA(isA<PreferenceWriteFailure>()),
        );
      });
    });
  }

  group('when the platform throws an Error', () {
    setUp(() => _usePlatform(ThrowingSharedPreferences(StateError('bug'))));

    test('AC-7: a read lets it through', () async {
      await expectLater(_newStore().readBool('k'), throwsStateError);
    });

    test('AC-7: a write lets it through', () async {
      await expectLater(
        _newStore().writeBool('k', value: true),
        throwsStateError,
      );
    });
  });
}
