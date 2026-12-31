import 'package:scaredy_cat/application/playback/playback_status_source.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

/// What warnings scheduled outside the app need to know about playback.
/// Notifies its listeners whenever any of it may have changed.
abstract interface class WarningPlayback implements PlaybackStatusSource {
  Duration get exactElapsed;
  Duration get leadTime;
  ScareFilter get scareFilter;
  WarnedScares get warned;

  /// The scares that warn: the movie's schedule with [scareFilter] applied.
  JumpScareSchedule get warningSchedule;

  /// Notifications warn, or have warned, about the scares at exactly these
  /// times, so the app doesn't. Replaces the earlier set.
  void leaveToNotifications(Set<Duration> scareTimes);
}
