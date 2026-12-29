import 'dart:typed_data';

/// A movie payload exactly as it downloaded, with the API version that
/// wrote it. The version is opaque here: only lib/data/ compares it.
final class StoredMoviePayload {
  const StoredMoviePayload({
    required this.bytes,
    required this.apiVersion,
    required this.savedAt,
  });

  final Uint8List bytes;
  final String apiVersion;
  final DateTime savedAt;
}
