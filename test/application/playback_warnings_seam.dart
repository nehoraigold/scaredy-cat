import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback/playback_controller.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

import '../fakes/fake_playback_clock.dart';
import '../fakes/recording_scare_warnings.dart';

/// A [PlaybackController] over [RecordingScareWarnings] and a fake clock,
/// counting its notifications.
class PlaybackWarningsSeam {
  PlaybackWarningsSeam([Movie? movie]) : _selection = _Selection(movie) {
    controller = PlaybackController(
      selection: _selection,
      clock: clock,
      warnings: warnings,
    )..addListener(() => notifications++);
  }

  final _Selection _selection;
  final clock = FakePlaybackClock();
  final warnings = RecordingScareWarnings();
  late final PlaybackController controller;
  int notifications = 0;

  set selected(Movie? movie) => _selection.value = movie;

  /// Notifies the selection's listeners without changing the movie.
  void renotifySelection() => _selection.renotify();

  /// Starts playback, ticks once at [elapsed] and forgets the calls so far.
  void playFrom(Duration elapsed) {
    controller.start();
    clock.tickAt(elapsed);
    warnings.calls.clear();
  }
}

class _Selection extends ValueNotifier<Movie?> {
  _Selection(super.value);

  void renotify() => notifyListeners();
}
