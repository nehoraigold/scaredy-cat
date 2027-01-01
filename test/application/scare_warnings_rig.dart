import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/warnings/preferred_scare_warnings.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';

import '../fakes/fake_app_use.dart';
import '../fakes/recording_jump_scare_alert.dart';
import '../fakes/recording_missed_warning_reporter.dart';
import '../fakes/scare_at.dart';
import '../fakes/skipped_warning_check_builder.dart';

/// [PreferredScareWarnings] over one scare at each of [scareSeconds], with a
/// recording alert, and a lead and a scare filter a test can change.
class ScareWarningsRig {
  ScareWarningsRig(List<int> scareSeconds, {int lead = 0})
    : leadTime = ValueNotifier(seconds(lead)),
      schedule = JumpScareSchedule(scareSeconds.map(seconds).map(scareAt)) {
    warnings = PreferredScareWarnings(
      alert: alert,
      leadTime: leadTime,
      scareFilter: scareFilter,
      skippedWarnings: buildSkippedWarningCheck(
        appUse: appUse,
        reporter: missedWarnings,
      ),
    );
  }

  final ValueNotifier<Duration> leadTime;
  final scareFilter = ValueNotifier(ScareFilter.all);
  final JumpScareSchedule schedule;
  final alert = RecordingJumpScareAlert();
  final appUse = FakeAppUse();
  final missedWarnings = RecordingMissedWarningReporter();
  late final PreferredScareWarnings warnings;

  bool warnAt(Duration position) => warnings.warnDueAt(position, schedule);

  List<Duration> get warnedTimes =>
      alert.warned.map((scare) => scare.time).toList();
}
