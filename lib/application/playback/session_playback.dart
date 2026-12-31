import 'package:scaredy_cat/application/playback/playback_status_source.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_schedule.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

/// What saving the running session needs to know about playback.
/// Notifies its listeners whenever any of it may have changed.
abstract interface class SessionPlayback implements PlaybackStatusSource {
  /// Null when nothing is selected.
  Movie? get movie;
  Duration get exactElapsed;
  WarnedScares get warned;

  /// The scares that warn.
  JumpScareSchedule get warningSchedule;
}
