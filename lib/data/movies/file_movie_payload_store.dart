import 'dart:io';

import 'package:scaredy_cat/data/movies/stored_movie_payload_codec.dart';
import 'package:scaredy_cat/data/platform_errors/platform_error_filter.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store.dart';
import 'package:scaredy_cat/domain/movies/movie_payload_store_failure.dart';
import 'package:scaredy_cat/domain/movies/stored_movie_payload.dart';

/// [MoviePayloadStore] as one file in the app's private folder. Not for web,
/// which has no file system.
class FileMoviePayloadStore implements MoviePayloadStore {
  FileMoviePayloadStore({
    required this._directory,
    this._codec = const StoredMoviePayloadCodec(),
  });

  static const fileName = 'movie_list.bin';
  static const pendingSuffix = '.pending';
  static const _errorFilter = PlatformErrorFilter(isWeb: false);

  final Future<Directory> Function() _directory;
  final StoredMoviePayloadCodec _codec;

  @override
  Future<StoredMoviePayload?> read() =>
      _errorFilter.guard(_readFile, const MoviePayloadReadFailure());

  @override
  Future<void> write(StoredMoviePayload payload) => _errorFilter.guard(
    () => _writeFile(payload),
    const MoviePayloadWriteFailure(),
  );

  Future<StoredMoviePayload?> _readFile() async {
    final file = await _file();
    if (!await file.exists()) return null;
    return _codec.decode(await file.readAsBytes());
  }

  // Writes a sibling file, then renames it over the saved one, so a crash
  // mid-write leaves the previous list intact.
  Future<void> _writeFile(StoredMoviePayload payload) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    final pending = File('${file.path}$pendingSuffix');
    await pending.writeAsBytes(_codec.encode(payload), flush: true);
    await pending.rename(file.path);
  }

  Future<File> _file() async => File('${(await _directory()).path}/$fileName');
}
