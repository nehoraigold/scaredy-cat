import 'package:scaredy_cat/application/playback/playback_status_source.dart';

/// What the viewer did to the timer since the app opened, never to which
/// movie.
abstract interface class TimerActivity implements PlaybackStatusSource {
  /// How often a movie was started. Resuming one, or continuing a saved
  /// session, isn't a start.
  int get startCount;

  /// How often the viewer moved the timer.
  int get moveCount;
}
