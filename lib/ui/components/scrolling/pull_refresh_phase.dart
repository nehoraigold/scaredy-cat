import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// Where a pull to refresh is, from how far the list is pulled down.
enum PullRefreshPhase {
  idle,
  pulling,
  armed,
  refreshing,
  settling;

  /// The phase after this one, given the pulled [extent] (the held space
  /// plus any overscroll) and whether a refresh is still running. An armed
  /// pull that drops back to [AppSizes.refreshHold] has been released, so
  /// the caller starts the refresh when the phase turns to [refreshing].
  PullRefreshPhase next({required double extent, required bool isRefreshing}) =>
      switch (this) {
        idle || pulling => _fromPull(extent),
        armed => extent <= AppSizes.refreshHold ? refreshing : armed,
        refreshing => isRefreshing ? refreshing : settling,
        settling => extent <= 0 ? idle : settling,
      };

  static PullRefreshPhase _fromPull(double extent) {
    if (extent <= 0) return idle;
    return extent < AppSizes.refreshTrigger ? pulling : armed;
  }
}
