import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/storage/shared_preferences_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/throwing_shared_preferences.dart';
import '../fakes/use_shared_preferences_platform.dart';

/// Stands in for a browser error: a thrown value that is neither an
/// [Exception] nor an [Error].
final class _JsLikeValue {
  const _JsLikeValue();
}

const _jsLikeValue = _JsLikeValue();

SharedPreferencesStore _storeThrowing(Object error, {required bool isWeb}) {
  useSharedPreferencesPlatform(ThrowingSharedPreferences(error));
  return SharedPreferencesStore(SharedPreferencesAsync(), isWeb: isWeb);
}

final _readFailure = throwsA(isA<PreferenceReadFailure>());
final _writeFailure = throwsA(isA<PreferenceWriteFailure>());

void _expectMapped(Object error, {required bool isWeb}) {
  test('a read throws only PreferenceReadFailure', () async {
    final store = _storeThrowing(error, isWeb: isWeb);
    await expectLater(store.readBool('k'), _readFailure);
  });

  test('a write throws only PreferenceWriteFailure', () async {
    final store = _storeThrowing(error, isWeb: isWeb);
    await expectLater(store.writeBool('k', value: true), _writeFailure);
  });

  test('AC-8 (#72): an int read throws only PreferenceReadFailure', () async {
    final store = _storeThrowing(error, isWeb: isWeb);
    await expectLater(store.readInt('k'), _readFailure);
  });

  test('AC-8 (#72): an int write throws only PreferenceWriteFailure', () async {
    final store = _storeThrowing(error, isWeb: isWeb);
    await expectLater(store.writeInt('k', value: 3), _writeFailure);
  });

  test('#355 AC-15: a string read throws only PreferenceReadFailure', () async {
    final store = _storeThrowing(error, isWeb: isWeb);
    await expectLater(store.readString('k'), _readFailure);
  });

  test(
    '#355 AC-15: a string write throws only PreferenceWriteFailure',
    () async {
      final store = _storeThrowing(error, isWeb: isWeb);
      await expectLater(store.writeString('k', value: 'v'), _writeFailure);
    },
  );

  test('AC-25: a remove throws only PreferenceWriteFailure', () async {
    final store = _storeThrowing(error, isWeb: isWeb);
    await expectLater(store.remove('k'), _writeFailure);
  });
}

void _expectPropagated(Object error, {required bool isWeb}) {
  test('a read lets it through', () async {
    final store = _storeThrowing(error, isWeb: isWeb);
    await expectLater(store.readBool('k'), throwsA(same(error)));
  });

  test('a write lets it through', () async {
    final store = _storeThrowing(error, isWeb: isWeb);
    await expectLater(store.writeBool('k', value: true), throwsA(same(error)));
  });

  test('a remove lets it through', () async {
    final store = _storeThrowing(error, isWeb: isWeb);
    await expectLater(store.remove('k'), throwsA(same(error)));
  });
}

void main() {
  group('AC-9: on web, a non-Exception, non-Error value is mapped', () {
    _expectMapped(_jsLikeValue, isWeb: true);
  });

  group('AC-10: on native, a non-Exception, non-Error value propagates', () {
    _expectPropagated(_jsLikeValue, isWeb: false);
  });

  for (final isWeb in [true, false]) {
    final exceptions = <String, Exception>{
      'PlatformException': PlatformException(code: 'broken'),
      'a generic Exception': Exception('broken'),
    };
    exceptions.forEach((name, exception) {
      group('AC-11, AC-14: $name (isWeb: $isWeb) is mapped', () {
        _expectMapped(exception, isWeb: isWeb);
      });
    });

    group('AC-12: an Error (isWeb: $isWeb) propagates', () {
      _expectPropagated(StateError('bug'), isWeb: isWeb);
    });
  }

  group('on web, after a failure', () {
    test('a second write fails the same way', () async {
      final store = _storeThrowing(_jsLikeValue, isWeb: true);

      await expectLater(store.writeBool('k', value: true), _writeFailure);
      await expectLater(store.writeBool('k', value: true), _writeFailure);
    });

    test('concurrent calls each fail with their own failure', () async {
      final store = _storeThrowing(_jsLikeValue, isWeb: true);

      await Future.wait([
        expectLater(store.writeBool('k', value: true), _writeFailure),
        expectLater(store.readBool('k'), _readFailure),
      ]);
    });
  });
}
