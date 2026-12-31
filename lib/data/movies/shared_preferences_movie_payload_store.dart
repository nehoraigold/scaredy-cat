import 'dart:convert';

import 'package:scaredy_cat/data/movies/stored_movie_payload_codec.dart';
import 'package:scaredy_cat/data/platform_errors/platform_error_filter.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store_failure.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [MoviePayloadStore] for web, which has no file system: the encoded
/// payload as one string key. Only decoded payloads are saved, and those are
/// UTF-8 JSON, so the encoding is lossless.
class SharedPreferencesMoviePayloadStore implements MoviePayloadStore {
  SharedPreferencesMoviePayloadStore(
    this._preferences, {
    required bool isWeb,
    this._codec = const StoredMoviePayloadCodec(),
  }) : _errorFilter = PlatformErrorFilter(isWeb: isWeb);

  static const key = 'saved_movie_list';

  final SharedPreferencesAsync _preferences;
  final PlatformErrorFilter _errorFilter;
  final StoredMoviePayloadCodec _codec;

  @override
  Future<StoredMoviePayload?> read() =>
      _errorFilter.guard(_readKey, const MoviePayloadReadFailure());

  @override
  Future<void> write(StoredMoviePayload payload) => _errorFilter.guard(
    () => _preferences.setString(key, utf8.decode(_codec.encode(payload))),
    const MoviePayloadWriteFailure(),
  );

  Future<StoredMoviePayload?> _readKey() async {
    final stored = await _preferences.getString(key);
    if (stored == null) return null;
    return _codec.decode(utf8.encode(stored));
  }
}
