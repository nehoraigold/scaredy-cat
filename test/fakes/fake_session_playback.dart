import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/application/playback/session_playback.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

/// A [SessionPlayback] whose state tests set directly. Nothing is selected
/// at first. Like the real controller, every change notifies.
class FakeSessionPlayback extends ChangeNotifier implements SessionPlayback {
  Movie? _movie;
  PlaybackStatus _status = PlaybackStatus.notStarted;
  Duration _exactElapsed = Duration.zero;

  @override
  Movie? get movie => _movie;

  @override
  PlaybackStatus get status => _status;

  @override
  Duration get exactElapsed => _exactElapsed;

  @override
  WarnedScares get warned => WarnedScares.none;

  @override
  JumpScareSchedule get warningSchedule =>
      JumpScareSchedule(_movie?.jumpScares ?? const []);

  bool get isListenedTo => hasListeners;

  /// Selects [movie], not started; null ends the session.
  void select(Movie? movie) => _change(() {
    _movie = movie;
    _status = PlaybackStatus.notStarted;
    _exactElapsed = Duration.zero;
  });

  void play() => _change(() => _status = PlaybackStatus.playing);
  void finish() => _change(() => _status = PlaybackStatus.finished);
  void moveTo(Duration elapsed) => _change(() => _exactElapsed = elapsed);

  /// A notification with nothing changed, like a tick within a second.
  void tick() => notifyListeners();

  void _change(VoidCallback change) {
    change();
    notifyListeners();
  }
}
