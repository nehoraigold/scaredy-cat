import 'dart:convert';
import 'dart:typed_data';

import 'package:scaredy_cat/domain/stored_movie_payload.dart';

/// The one home of the saved movie payload format: a header line
/// `<apiVersion> <savedAt as UTC ISO-8601>\n`, then the payload bytes
/// unchanged.
final class StoredMoviePayloadCodec {
  const StoredMoviePayloadCodec();

  static const _headerEnd = 0x0A;
  static const _separator = ' ';

  Uint8List encode(StoredMoviePayload payload) {
    final savedAt = payload.savedAt.toUtc().toIso8601String();
    final header = utf8.encode('${payload.apiVersion}$_separator$savedAt\n');
    return Uint8List.fromList([...header, ...payload.bytes]);
  }

  /// Throws [FormatException] when the header is missing or malformed.
  StoredMoviePayload decode(Uint8List stored) {
    final headerEnd = stored.indexOf(_headerEnd);
    if (headerEnd < 0) throw const FormatException('No header line');
    final header = utf8.decode(stored.sublist(0, headerEnd)).split(_separator);
    if (header.length != 2 || header.first.isEmpty) {
      throw const FormatException('Malformed header');
    }
    return StoredMoviePayload(
      bytes: stored.sublist(headerEnd + 1),
      apiVersion: header.first,
      savedAt: _parseUtc(header.last),
    );
  }

  DateTime _parseUtc(String text) {
    final savedAt = DateTime.parse(text);
    if (!savedAt.isUtc) throw const FormatException('savedAt is not UTC');
    return savedAt;
  }
}
