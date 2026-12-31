import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

/// What the user is told about each [MovieLoadFailure]: a title and a detail
/// line. The only home of this copy (why: #107).
final class MovieLoadFailureMessage {
  const MovieLoadFailureMessage._({required this.title, required this.detail});

  factory MovieLoadFailureMessage.of(MovieLoadFailure failure) =>
      switch (failure) {
        MovieNetworkFailure() => _network,
        MovieServerFailure(:final statusCode) => _server(statusCode),
        MovieDataFailure() => _data,
      };

  static const _network = MovieLoadFailureMessage._(
    title: "Can't reach the server",
    detail: 'Check your connection and try again.',
  );

  static const _data = MovieLoadFailureMessage._(
    title: "We couldn't read the movie list",
    detail: 'Please try again later.',
  );

  static MovieLoadFailureMessage _server(int statusCode) =>
      MovieLoadFailureMessage._(
        title: 'The movie server had a problem',
        detail: 'Error $statusCode. Please try again later.',
      );

  final String title;
  final String detail;
}
