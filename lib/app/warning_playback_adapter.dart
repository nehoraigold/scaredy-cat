import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/application/warning_playback.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/scare_filter.dart';
import 'package:scaredy_cat/domain/warned_scares.dart';

/// [PlaybackController] seen as [WarningPlayback].
// The controller is at its size limit, so it can't implement the interface
// itself until #342 splits it; that issue deletes this adapter.
class WarningPlaybackAdapter implements WarningPlayback {
  const WarningPlaybackAdapter(this._playback);

  final PlaybackController _playback;

  @override
  PlaybackStatus get status => _playback.status;

  @override
  Duration get exactElapsed => _playback.exactElapsed;

  @override
  Duration get leadTime => _playback.leadTime;

  @override
  ScareFilter get scareFilter => _playback.scareFilter;

  @override
  WarnedScares get warned => _playback.warned;

  @override
  JumpScareSchedule get warningSchedule => _playback.warningSchedule;

  @override
  void addListener(VoidCallback listener) => _playback.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _playback.removeListener(listener);
}
