import 'package:scaredy_cat/application/movies/movie_selection.dart';
import 'package:scaredy_cat/application/playback/session_auto_end.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';

import '../fakes/fake_one_shot_timer.dart';
import '../fakes/fake_playback_status_source.dart';

/// [SessionAutoEnd] over a real [MovieSelection], a fake playback status and
/// a fake timer.
class SessionAutoEndRig {
  SessionAutoEndRig(Movie movie) {
    selection.select(movie);
    autoEnd = SessionAutoEnd(
      playback: playback,
      selection: selection,
      timer: timer,
    );
  }

  final selection = MovieSelection();
  final playback = FakePlaybackStatusSource();
  final timer = FakeOneShotTimer();
  late final SessionAutoEnd autoEnd;
}
