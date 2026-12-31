import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/movies/movie_refresh_notice.dart';
import 'package:scaredy_cat/application/movies/refresh_failure_reporter.dart';

/// Holds the one refresh failure waiting to be shown, until the Movies tab
/// [take]s it.
class MovieRefreshNotices extends ChangeNotifier
    implements RefreshFailureReporter {
  MovieRefreshNotice? _pending;

  MovieRefreshNotice? get pending => _pending;

  @override
  void report(MovieRefreshNotice notice) {
    _pending = notice;
    notifyListeners();
  }

  @override
  void withdrawPending() => _pending = null;

  /// The pending notice, cleared so it shows only once. Doesn't notify: the
  /// caller is the one showing it.
  MovieRefreshNotice? take() {
    final notice = _pending;
    _pending = null;
    return notice;
  }
}
