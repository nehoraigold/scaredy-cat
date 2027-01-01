import 'package:scaredy_cat/data/platform_errors/report_platform_failure.dart';
import 'package:scaredy_cat/domain/warnings/missed_warning.dart';
import 'package:scaredy_cat/domain/warnings/missed_warning_reporter.dart';

/// Reports a missed warning like a failed one, so it takes the same way to
/// the backend as every error.
class ReportedMissedWarnings implements MissedWarningReporter {
  const ReportedMissedWarnings();

  @override
  void report(MissedWarning warning) => reportPlatformFailure(
    warning,
    StackTrace.empty,
    library: 'jump scare warnings',
    action: switch (warning) {
      MissedWarning.whileInUse => 'warning while the app was in use',
      MissedWarning.whileAway => 'warning while the app was not in use',
    },
    isWarningFailure: true,
  );
}
