import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/playback/restored_session.dart';
import 'package:scaredy_cat/domain/playback/saved_session.dart';

import 'usage_rig.dart';

/// Continues [saved], a session of [movie], the moment it was saved, as
/// SessionRestorer does.
void restoreSession(UsageRig rig, Movie movie, SavedSession saved) {
  rig.playback.restore(RestoredSession.of(saved, movie, now: saved.savedAt)!);
  rig.timer.rig.selection.value = movie;
}
