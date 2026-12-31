import 'package:scaredy_cat/application/movies/movie_refresh_notice.dart';
import 'package:scaredy_cat/application/movies/refresh_failure_reporter.dart';

/// Records every notice reported and every withdrawal.
class RecordingRefreshFailureReporter implements RefreshFailureReporter {
  final List<MovieRefreshNotice> reported = [];
  int withdrawals = 0;

  @override
  void report(MovieRefreshNotice notice) => reported.add(notice);

  @override
  void withdrawPending() => withdrawals++;
}
