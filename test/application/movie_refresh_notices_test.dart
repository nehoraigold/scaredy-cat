import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/movies/movie_refresh_notice.dart';
import 'package:scaredy_cat/application/movies/movie_refresh_notices.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';

MovieRefreshNotice _notice() => MovieRefreshNotice(
  const MovieNetworkFailure(),
  savedAt: DateTime.utc(2026, 12, 12),
  reportedAt: DateTime.utc(2026, 12, 29),
);

void main() {
  test('AC-23: report replaces the pending notice and notifies', () {
    final notices = MovieRefreshNotices();
    var notifications = 0;
    notices.addListener(() => notifications++);
    final first = _notice();
    final second = _notice();

    notices
      ..report(first)
      ..report(second);

    expect(notices.pending, same(second));
    expect(notifications, 2);
  });

  test('AC-23: take returns the notice once, without notifying', () {
    final notices = MovieRefreshNotices();
    final notice = _notice();
    notices.report(notice);
    var notifications = 0;
    notices.addListener(() => notifications++);

    expect(notices.take(), same(notice));
    expect(notices.take(), isNull);
    expect(notifications, 0);
  });

  test('AC-23: a second report with the same words is a new notice', () {
    final notices = MovieRefreshNotices();
    final first = _notice();
    notices.report(first);
    notices.take();

    notices.report(_notice());

    expect(notices.take(), isNot(same(first)));
  });

  test('withdrawPending drops a notice that has not shown', () {
    final notices = MovieRefreshNotices()..report(_notice());

    notices.withdrawPending();

    expect(notices.take(), isNull);
  });
}
