/// Where the movie list comes from, fixed at startup.
final class MovieDataSource {
  const MovieDataSource.bundled() : backendHost = null;
  const MovieDataSource.backend(String this.backendHost);

  /// Null for the bundled list. Only the host, never the path or userinfo,
  /// so nothing secret in the backend URL can be shown.
  final String? backendHost;

  @override
  bool operator ==(Object other) =>
      other is MovieDataSource && other.backendHost == backendHost;

  @override
  int get hashCode => backendHost.hashCode;
}
