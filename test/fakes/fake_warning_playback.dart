import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/application/warnings/warning_playback.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

/// A [WarningPlayback] whose state tests set directly. Like the real
/// controller, every change notifies, and so does [tick].
class FakeWarningPlayback extends ChangeNotifier implements WarningPlayback {
  FakeWarningPlayback(Movie movie)
    : _schedule = JumpScareSchedule(movie.jumpScares);

  final JumpScareSchedule _schedule;

  @override
  PlaybackStatus status = PlaybackStatus.notStarted;
  @override
  Duration exactElapsed = Duration.zero;
  Duration _leadTime = Duration.zero;
  ScareFilter _scareFilter = ScareFilter.all;
  WarnedScares _warned = WarnedScares.none;

  @override
  Duration get leadTime => _leadTime;
  set leadTime(Duration value) => _change(() => _leadTime = value);

  @override
  ScareFilter get scareFilter => _scareFilter;
  set scareFilter(ScareFilter value) => _change(() => _scareFilter = value);

  @override
  WarnedScares get warned => _warned;
  set warned(WarnedScares value) => _change(() => _warned = value);

  @override
  JumpScareSchedule get warningSchedule => _scareFilter.applyTo(_schedule);

  @override
  void leaveToNotifications(Set<Duration> scareTimes) =>
      warned = _warned.withNotifications(scareTimes);

  bool get isListenedTo => hasListeners;

  void play() => _change(() => status = PlaybackStatus.playing);
  void pause() => _change(() => status = PlaybackStatus.paused);
  void finish() => _change(() => status = PlaybackStatus.finished);
  void moveTo(Duration elapsed) => _change(() => exactElapsed = elapsed);

  /// A new session, as when the selection changes or ends.
  void reset() => _change(() {
    status = PlaybackStatus.notStarted;
    exactElapsed = Duration.zero;
    _warned = WarnedScares.none;
  });

  /// A notification with nothing changed, like a tick within a second.
  void tick() => notifyListeners();

  void _change(VoidCallback change) {
    change();
    notifyListeners();
  }
}
