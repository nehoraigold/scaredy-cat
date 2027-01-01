import 'package:scaredy_cat/domain/warnings/missed_warning.dart';
import 'package:scaredy_cat/domain/warnings/missed_warning_reporter.dart';

/// For the web and desktop, where a sleeping computer looks like a frozen
/// app.
class NoMissedWarnings implements MissedWarningReporter {
  const NoMissedWarnings();

  @override
  void report(MissedWarning warning) {}
}
