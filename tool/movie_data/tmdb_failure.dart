/// TMDB could not answer. The message gives only a status or a cause, never
/// a header or the token.
final class TmdbFailure implements Exception {
  const TmdbFailure(this.message);

  final String message;

  @override
  String toString() => 'TmdbFailure: $message';
}
