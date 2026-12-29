/// What screen readers hear from a pull to refresh. No words show on
/// screen: the arrow carries the meaning.
final class PullRefreshLabels {
  const PullRefreshLabels({
    required this.armed,
    required this.refreshing,
    required this.updated,
    required this.action,
  });

  /// Said when a pull passes the trigger.
  final String armed;

  /// Said while the refresh runs.
  final String refreshing;

  /// Announced when the refresh changed the list.
  final String updated;

  /// The custom semantics action that refreshes without a pull.
  final String action;
}
