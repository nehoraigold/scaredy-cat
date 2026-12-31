import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/data/movies/shared_preferences_movie_payload_store.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store_failure.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';

import '../fakes/movie_payloads.dart';
import '../fakes/throwing_shared_preferences.dart';
import '../fakes/use_shared_preferences_platform.dart';

/// Stands in for a browser error: a thrown value that is neither an
/// [Exception] nor an [Error].
final class _JsLikeValue {
  const _JsLikeValue();
}

final _payload = StoredMoviePayload(
  bytes: Uint8List.fromList(MoviePayloads.twoMovies),
  apiVersion: 'v1',
  savedAt: DateTime.utc(2026, 12, 29, 21),
);

SharedPreferencesMoviePayloadStore _newStore() =>
    SharedPreferencesMoviePayloadStore(SharedPreferencesAsync(), isWeb: true);

void main() {
  group('EC-7: over working browser storage', () {
    setUp(
      () =>
          useSharedPreferencesPlatform(InMemorySharedPreferencesAsync.empty()),
    );

    test('nothing saved reads as null', () async {
      expect(await _newStore().read(), isNull);
    });

    test('a payload written by one store is read by a new one', () async {
      await _newStore().write(_payload);

      final read = await _newStore().read();
      expect(read?.bytes, _payload.bytes);
      expect(read?.apiVersion, _payload.apiVersion);
      expect(read?.savedAt, _payload.savedAt);
    });

    test('a corrupt value throws only MoviePayloadReadFailure', () async {
      await SharedPreferencesAsync().setString(
        SharedPreferencesMoviePayloadStore.key,
        'no header',
      );

      await expectLater(
        _newStore().read(),
        throwsA(isA<MoviePayloadReadFailure>()),
      );
    });
  });

  group('EC-7: failing storage is filtered into the port failures', () {
    final expected = <String, Object>{
      'PlatformException': PlatformException(code: 'broken'),
      'a browser error': const _JsLikeValue(),
    };
    expected.forEach((name, error) {
      test('$name on read and write', () async {
        useSharedPreferencesPlatform(ThrowingSharedPreferences(error));

        await expectLater(
          _newStore().read(),
          throwsA(isA<MoviePayloadReadFailure>()),
        );
        await expectLater(
          _newStore().write(_payload),
          throwsA(isA<MoviePayloadWriteFailure>()),
        );
      });
    });

    test('a Dart Error is a bug and propagates', () async {
      final bug = StateError('bug');
      useSharedPreferencesPlatform(ThrowingSharedPreferences(bug));

      await expectLater(_newStore().read(), throwsA(same(bug)));
      await expectLater(_newStore().write(_payload), throwsA(same(bug)));
    });
  });
}
