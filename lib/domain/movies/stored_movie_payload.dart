import 'dart:typed_data';

/// A movie payload exactly as it downloaded, with the API version that
/// wrote it. The version and [entityTag] are opaque here: only lib/data/
/// reads them.
final class StoredMoviePayload {
  const StoredMoviePayload({
    required this.bytes,
    required this.apiVersion,
    required this.savedAt,
    this.entityTag,
  });

  final Uint8List bytes;
  final String apiVersion;
  final DateTime savedAt;

  /// The backend's ETag for [bytes], or null when it sent none.
  final String? entityTag;
}
