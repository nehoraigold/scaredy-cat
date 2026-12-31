import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/application/playback/playback_status_source.dart';
import 'package:scaredy_cat/domain/playback/one_shot_timer.dart';

/// Ends the session [delay] after playback finishes, so a finished movie
/// doesn't stay selected forever.
class SessionAutoEnd {
  SessionAutoEnd({
    required this._playback,
    required this._selection,
    required this._timer,
  }) {
    _playback.addListener(_update);
    _update();
  }

  static const delay = Duration(minutes: 1);

  final PlaybackStatusSource _playback;
  final MovieSelection _selection;
  final OneShotTimer _timer;
  bool _wasFinished = false;

  // Playback notifies every second, so only the change into finished starts
  // the minute; later notifications while finished must not restart it.
  void _update() {
    final isFinished = _playback.status == PlaybackStatus.finished;
    if (isFinished == _wasFinished) return;
    _wasFinished = isFinished;
    if (isFinished) {
      _timer.start(delay, _selection.clear);
    } else {
      _timer.cancel();
    }
  }

  void dispose() {
    _playback.removeListener(_update);
    _timer.cancel();
  }
}
