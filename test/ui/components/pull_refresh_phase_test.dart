import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/scrolling/pull_refresh_phase.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

PullRefreshPhase _next(
  PullRefreshPhase phase,
  double extent, {
  bool isRefreshing = false,
}) => phase.next(extent: extent, isRefreshing: isRefreshing);

void main() {
  const trigger = AppSizes.refreshTrigger;
  const hold = AppSizes.refreshHold;

  test('AC-3: no pull is idle', () {
    expect(_next(PullRefreshPhase.idle, 0), PullRefreshPhase.idle);
    expect(_next(PullRefreshPhase.pulling, 0), PullRefreshPhase.idle);
  });

  test('AC-3: a pull short of the trigger is pulling; 63.9 still is', () {
    expect(_next(PullRefreshPhase.idle, 10), PullRefreshPhase.pulling);
    expect(_next(PullRefreshPhase.pulling, 63.9), PullRefreshPhase.pulling);
  });

  test('AC-3: exactly the trigger, or past it, is armed', () {
    expect(_next(PullRefreshPhase.pulling, trigger), PullRefreshPhase.armed);
    expect(_next(PullRefreshPhase.idle, trigger + 50), PullRefreshPhase.armed);
  });

  test('AC-3: armed stays armed above the hold, and dropping back to it is '
      'the release', () {
    expect(_next(PullRefreshPhase.armed, trigger - 1), PullRefreshPhase.armed);
    expect(_next(PullRefreshPhase.armed, hold), PullRefreshPhase.refreshing);
  });

  test('AC-3: refreshing lasts while the refresh runs, then settles', () {
    expect(
      _next(PullRefreshPhase.refreshing, hold, isRefreshing: true),
      PullRefreshPhase.refreshing,
    );
    expect(_next(PullRefreshPhase.refreshing, hold), PullRefreshPhase.settling);
  });

  test('AC-3: settling lasts until the space is gone, then is idle', () {
    expect(_next(PullRefreshPhase.settling, 20), PullRefreshPhase.settling);
    expect(_next(PullRefreshPhase.settling, 0), PullRefreshPhase.idle);
  });
}
