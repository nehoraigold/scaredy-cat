import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

/// A failed refresh the user should be told about. Equal only to itself, so
/// a second failure with the same words still counts as new.
final class MovieRefreshNotice {
  const MovieRefreshNotice(
    this.failure, {
    required this.savedAt,
    required this.reportedAt,
  });

  final MovieLoadFailure failure;

  /// The last good download: when the list on screen was saved.
  final DateTime savedAt;

  /// When the refresh failed, which decides whether the date shows a year.
  final DateTime reportedAt;
}
