/// Runs one action after a delay, unless cancelled first.
abstract interface class OneShotTimer {
  /// Replaces any pending action.
  void start(Duration delay, void Function() action);

  /// Does nothing if no action is pending.
  void cancel();
}
