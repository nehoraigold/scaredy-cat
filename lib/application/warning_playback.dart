import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/scare_filter.dart';
import 'package:scaredy_cat/domain/warned_scares.dart';

/// What warnings scheduled outside the app need to know about playback.
/// Notifies its listeners whenever any of it may have changed.
abstract interface class WarningPlayback implements Listenable {
  PlaybackStatus get status;
  Duration get exactElapsed;
  Duration get leadTime;
  ScareFilter get scareFilter;
  WarnedScares get warned;

  /// The scares that warn: the movie's schedule with [scareFilter] applied.
  JumpScareSchedule get warningSchedule;
}
