import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';

/// Playback's status. Notifies whenever it may have changed, which can be
/// every tick, so listeners must ignore repeats.
abstract interface class PlaybackStatusSource implements Listenable {
  PlaybackStatus get status;
}
