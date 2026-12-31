/// Buzzes the phone at set wall-clock times, even with the app closed.
///
/// It takes times only, never a jump scare, so no scare data can reach a
/// notification.
abstract interface class BackgroundWarningScheduler {
  /// Replaces every pending warning with one at each of [times], each firing
  /// at the start of its time's whole second.
  ///
  /// Completes with the [times] now pending: without any too close to
  /// schedule, and empty when notifications can't arrive or a call failed.
  /// Calls take effect in the order they were made, and a failure is
  /// reported and turns background warnings off for the rest of the session.
  /// It never throws.
  Future<Set<DateTime>> scheduleAt(List<DateTime> times);

  /// Cancels every pending warning. Fire and forget: it takes effect in turn
  /// and never throws, like [scheduleAt].
  void cancelAll();

  /// Cancels every pending warning, in turn, and completes with how many
  /// there were: none of those was delivered. Null when a call failed, so it
  /// isn't known. It never throws.
  Future<int?> takeBackAll();
}
