import 'package:scaredy_cat/domain/movies/movie_data_source.dart';

abstract final class BackendUri {
  static const environmentKey = 'BACKEND_URL';

  static const _requiredScheme = 'https';
  static const _pathSeparator = '/';

  // The app adds the API version itself, so a version here would double it.
  static final _versionSegment = RegExp(r'^v\d+$');

  /// A blank value means no backend is configured.
  static bool isUnset(String raw) => raw.trim().isEmpty;

  /// The bundled list when [raw] is unset, else the backend's host alone.
  /// A set but invalid value throws, as [parse] does.
  static MovieDataSource dataSourceOf(String raw) => isUnset(raw)
      ? const MovieDataSource.bundled()
      : MovieDataSource.backend(parse(raw).host);

  static Uri parse(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || !_isValidBackend(uri)) {
      throw ArgumentError.value(
        raw,
        environmentKey,
        'must be only the backend address: an absolute https URL with a host, '
        'no query or fragment, and no API version path (the app adds it). '
        'Pass --dart-define=$environmentKey=https://<host>/',
      );
    }
    return _withTrailingSlash(uri);
  }

  static bool _isValidBackend(Uri uri) =>
      uri.scheme == _requiredScheme &&
      uri.host.isNotEmpty &&
      !uri.hasQuery &&
      !uri.hasFragment &&
      !_endsWithVersion(uri);

  static bool _endsWithVersion(Uri uri) {
    final segments = uri.pathSegments.where((segment) => segment.isNotEmpty);
    return segments.isNotEmpty && _versionSegment.hasMatch(segments.last);
  }

  static Uri _withTrailingSlash(Uri uri) => uri.path.endsWith(_pathSeparator)
      ? uri
      : uri.replace(path: '${uri.path}$_pathSeparator');
}
