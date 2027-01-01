import 'dart:async';

import 'package:scaredy_cat/application/diagnostics/report_queue.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/application/playback/playback_status_source.dart';
import 'package:scaredy_cat/domain/device/app_visibility.dart';
import 'package:scaredy_cat/domain/diagnostics/report_sender.dart';

/// Sends the whole [ReportQueue] in one request while the app is visible and
/// no movie plays. A failed send has no retry timer: it waits for a new
/// report, the app coming back or playback stopping.
class ReportDelivery {
  ReportDelivery({
    required this._queue,
    required this._sender,
    required this._playback,
    required this._visibility,
  }) : _wasPlaying = _playback.status == PlaybackStatus.playing {
    _queue.onNewReports = _sendIfAllowed;
    _playback.addListener(_followPlayback);
    _visibility.onChanged = _sendIfAllowed;
    _sendIfAllowed();
  }

  final ReportQueue _queue;
  final ReportSender _sender;
  final PlaybackStatusSource _playback;
  final AppVisibility _visibility;

  bool _wasPlaying;
  bool _isSending = false;
  bool _isDisposed = false;

  bool get _isPlaying => _playback.status == PlaybackStatus.playing;

  bool get _maySend =>
      !_isDisposed &&
      !_isSending &&
      !_isPlaying &&
      _visibility.isVisible &&
      _queue.unsent.isNotEmpty;

  // Playback notifies every second, and a tick must not retry a failed send.
  void _followPlayback() {
    if (_isPlaying == _wasPlaying) return;
    _wasPlaying = _isPlaying;
    _sendIfAllowed();
  }

  void _sendIfAllowed() {
    if (_maySend) unawaited(_send());
  }

  Future<void> _send() async {
    final sent = _queue.unsent;
    _isSending = true;
    try {
      if (!await _sender.send(sent) || _isDisposed) return;
      _queue.remove(sent);
    } finally {
      _isSending = false;
    }
    _sendIfAllowed();
  }

  void dispose() {
    _isDisposed = true;
    _playback.removeListener(_followPlayback);
    _visibility.dispose();
  }
}
