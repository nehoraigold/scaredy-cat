import 'package:scaredy_cat/domain/warnings/missed_warning.dart';
import 'package:scaredy_cat/domain/warnings/missed_warning_reporter.dart';

/// Records every missed warning, oldest first.
class RecordingMissedWarningReporter implements MissedWarningReporter {
  final reported = <MissedWarning>[];

  @override
  void report(MissedWarning warning) => reported.add(warning);
}
