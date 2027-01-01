import 'package:scaredy_cat/domain/warnings/missed_warning.dart';

/// Tells the people who fix the app about a missed warning.
abstract interface class MissedWarningReporter {
  /// Takes no scare, so no scare data can leave. Never throws, and nothing
  /// waits for it.
  void report(MissedWarning warning);
}
