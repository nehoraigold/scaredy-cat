import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/domain/playback/playback_range.dart';

/// Playback that can be held while the viewer picks a new time. Its clock runs
/// on underneath, but nothing warns and the movie doesn't finish.
abstract interface class HoldablePlayback implements Listenable {
  Duration get exactElapsed;

  /// Where it may be let go.
  PlaybackRange get range;

  /// False again once let go, or in a new session.
  bool get isHeld;

  /// Returns whether it's held: only a started, unfinished movie can be.
  bool hold();

  /// Moves playback to [at], or leaves it where it would be without the hold
  /// when that is null. Does nothing when not held.
  void letGo({Duration? at});
}
