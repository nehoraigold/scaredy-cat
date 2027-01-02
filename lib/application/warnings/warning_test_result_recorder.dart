import 'package:scaredy_cat/domain/storage/preference_store_failure.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';

/// Saves the answer to a background warning test.
abstract interface class WarningTestResultRecorder {
  /// Throws a [PreferenceWriteFailure] when saving fails.
  Future<void> recordResult(WarningTestResult result);
}
