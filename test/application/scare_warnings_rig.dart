import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/lead_time_scare_warnings.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';

import '../fakes/recording_jump_scare_alert.dart';
import '../fakes/scare_at.dart';

/// [LeadTimeScareWarnings] over one scare at each of [scareSeconds], with a
/// recording alert and a lead a test can change.
class ScareWarningsRig {
  ScareWarningsRig(List<int> scareSeconds, {int lead = 0})
    : leadTime = ValueNotifier(seconds(lead)),
      schedule = JumpScareSchedule(scareSeconds.map(seconds).map(scareAt)) {
    warnings = LeadTimeScareWarnings(alert: alert, leadTime: leadTime);
  }

  final ValueNotifier<Duration> leadTime;
  final JumpScareSchedule schedule;
  final alert = RecordingJumpScareAlert();
  late final LeadTimeScareWarnings warnings;

  bool warnAt(Duration position) => warnings.warnDueAt(position, schedule);

  List<Duration> get warnedTimes =>
      alert.warned.map((scare) => scare.time).toList();
}
