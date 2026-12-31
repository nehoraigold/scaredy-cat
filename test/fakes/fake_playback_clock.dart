import 'dart:async';

import 'package:scaredy_cat/domain/playback/playback_clock.dart';

/// A clock whose time only moves when the test says so.
///
/// Like the real clock, [elapsed] only advances while running, and a tick
/// emits the current [elapsed].
class FakePlaybackClock implements PlaybackClock {
  final _ticks = StreamController<Duration>.broadcast(sync: true);
  Duration _elapsed = Duration.zero;
  bool _isRunning = false;
  int _resetCount = 0;
  bool _isDisposed = false;

  int get resetCount => _resetCount;

  bool get isDisposed => _isDisposed;

  @override
  Duration get elapsed => _elapsed;

  @override
  bool get isRunning => _isRunning;

  @override
  Stream<Duration> get ticks => _ticks.stream;

  /// Moves time to [elapsed] and emits a tick. Time stays put while paused.
  void tickAt(Duration elapsed) {
    if (_isRunning) _elapsed = elapsed;
    emitTick();
  }

  void emitTick() {
    if (!_isDisposed) _ticks.add(_elapsed);
  }

  @override
  void start() => _isRunning = true;

  @override
  void pause() => _isRunning = false;

  @override
  void reset() {
    _resetCount++;
    _isRunning = false;
    _elapsed = Duration.zero;
  }

  @override
  void seekTo(Duration position) {
    if (position.isNegative) {
      throw ArgumentError.value(position, 'position', 'must not be negative');
    }
    _elapsed = position;
  }

  @override
  Future<void> dispose() {
    _isDisposed = true;
    _isRunning = false;
    return _ticks.close();
  }
}
