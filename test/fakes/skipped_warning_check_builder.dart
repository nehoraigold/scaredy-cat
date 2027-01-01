import 'package:scaredy_cat/application/warnings/skipped_warning_check.dart';
import 'package:scaredy_cat/domain/device/app_use.dart';
import 'package:scaredy_cat/domain/warnings/missed_warning_reporter.dart';

import 'fake_app_use.dart';
import 'recording_missed_warning_reporter.dart';

/// A [SkippedWarningCheck] over new fakes, unless the test passes its own.
SkippedWarningCheck buildSkippedWarningCheck({
  AppUse? appUse,
  MissedWarningReporter? reporter,
}) => SkippedWarningCheck(
  appUse: appUse ?? FakeAppUse(),
  reporter: reporter ?? RecordingMissedWarningReporter(),
);
