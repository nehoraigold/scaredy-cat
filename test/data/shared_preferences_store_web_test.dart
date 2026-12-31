@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/storage/shared_preferences_store.dart';
import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_web/shared_preferences_web.dart';

const _key = 'issue_180_probe';

JSObject get _storagePrototype =>
    (globalContext['Storage']! as JSObject)['prototype']! as JSObject;

JSFunction _storageMethod(String name) =>
    _storagePrototype[name]! as JSFunction;

/// Makes `Storage.prototype[name]` throw a full store's DOMException, as
/// the browser does, and restores the original after the test.
void _makeStorageThrow(String name) {
  final original = _storageMethod(name);
  addTearDown(() => _storagePrototype[name] = original);
  // Built in JS so the browser, not Dart, throws the DOMException.
  _storagePrototype[name] = (globalContext['Function']! as JSFunction)
      .callAsConstructor<JSFunction>(
        "throw new DOMException('full', 'QuotaExceededError');".toJS,
      );
}

SharedPreferencesStore _newStore() =>
    SharedPreferencesStore(SharedPreferencesAsync(), isWeb: true);

void main() {
  final originalSetItem = _storageMethod('setItem');
  final originalGetItem = _storageMethod('getItem');

  // Tests don't run the app's plugin registrant, so install the real web
  // plugin by hand.
  setUpAll(() => SharedPreferencesAsyncWeb.registerWith(null));

  setUp(() async {
    await SharedPreferencesAsync().remove(_key);
  });

  test('AC-1: a throwing setItem makes writeBool throw '
      'PreferenceWriteFailure', () async {
    _makeStorageThrow('setItem');

    await expectLater(
      _newStore().writeBool(_key, value: true),
      throwsA(isA<PreferenceWriteFailure>()),
    );
  });

  test('AC-2: a throwing getItem makes readBool throw '
      'PreferenceReadFailure', () async {
    // The plugin calls getItem only for keys that exist.
    await _newStore().writeBool(_key, value: true);
    _makeStorageThrow('getItem');

    await expectLater(
      _newStore().readBool(_key),
      throwsA(isA<PreferenceReadFailure>()),
    );
  });

  test('AC-4: unpatched storage round-trips a value', () async {
    await _newStore().writeBool(_key, value: true);

    expect(await _newStore().readBool(_key), true);
  });

  test('AC-5: earlier patches were restored', () {
    expect(
      _storageMethod('setItem').strictEquals(originalSetItem).toDart,
      true,
    );
    expect(
      _storageMethod('getItem').strictEquals(originalGetItem).toDart,
      true,
    );
  });
}
