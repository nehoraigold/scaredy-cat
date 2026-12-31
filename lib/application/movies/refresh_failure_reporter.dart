import 'package:scaredy_cat/application/movies/movie_refresh_notice.dart';

/// Where the movie list reports a failed refresh the user should hear about.
abstract interface class RefreshFailureReporter {
  void report(MovieRefreshNotice notice);

  /// A good download makes a notice that hasn't shown yet obsolete.
  void withdrawPending();
}
