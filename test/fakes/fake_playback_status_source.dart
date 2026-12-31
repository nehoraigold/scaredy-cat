import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/application/playback/playback_status_source.dart';

/// A [PlaybackStatusSource] whose status tests set directly. Like the real
/// controller, every change notifies, and so does [tick].
class FakePlaybackStatusSource extends ChangeNotifier
    implements PlaybackStatusSource {
  PlaybackStatus _status = PlaybackStatus.notStarted;

  @override
  PlaybackStatus get status => _status;

  bool get isListenedTo => hasListeners;

  void play() => _moveTo(PlaybackStatus.playing);
  void pause() => _moveTo(PlaybackStatus.paused);
  void finish() => _moveTo(PlaybackStatus.finished);

  /// A new session, as when the selection changes or ends.
  void reset() => _moveTo(PlaybackStatus.notStarted);

  /// A notification with nothing changed, like a tick within a second.
  void tick() => notifyListeners();

  void _moveTo(PlaybackStatus status) {
    _status = status;
    notifyListeners();
  }
}
