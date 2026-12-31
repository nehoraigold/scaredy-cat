import 'package:scaredy_cat/domain/warnings/warning_test_failure.dart';

/// Sends one test background warning that looks and buzzes exactly like a
/// real one, on a slot that movie warnings never touch.
abstract interface class WarningTestSender {
  /// Replaces any pending test with one at [time]. Throws
  /// [WarningTestFailure].
  Future<void> sendAt(DateTime time);

  /// Cancels a pending or delivered test. Never throws.
  Future<void> cancel();
}
