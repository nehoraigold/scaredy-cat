import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback/holdable_playback.dart';
import 'package:scaredy_cat/domain/device/app_use.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';
import 'package:scaredy_cat/domain/playback/playback_drag.dart';

/// Holds playback while the viewer drags it to a new time, and confirms the
/// grab and each arrival at a stop with a tap. Leaving the app cancels the
/// drag, because a hold that never ends would silence every warning.
class PlaybackDragController extends ChangeNotifier {
  PlaybackDragController({
    required this._playback,
    required this._feedback,
    required this._appUse,
  }) {
    _playback.addListener(_dropOnceLetGo);
    _appUse.onChanged = _cancelIfAway;
  }

  final HoldablePlayback _playback;
  final TapFeedback _feedback;
  final AppUse _appUse;

  PlaybackDrag? _drag;

  /// Null while playback isn't held.
  PlaybackDrag? get drag => _drag;

  // AppUse reports only changes, so a grab made while already away would
  // never be cancelled.
  void grab() {
    if (_drag != null || !_appUse.isInUse || !_playback.hold()) return;
    _drag = PlaybackDrag.from(_playback.exactElapsed, range: _playback.range);
    _feedback.confirmTap();
    notifyListeners();
  }

  /// Turns the ring by [turns]: 1 is the whole ring, negative is back.
  void turnBy(double turns) {
    final before = _drag?.startingAt(_playback.exactElapsed);
    if (before == null) return;
    final after = before.turnedBy(turns);
    _drag = after;
    if (after.isAtStop && after.position != before.position) {
      _feedback.confirmTap();
    }
    notifyListeners();
  }

  /// Moves playback to the dragged time, or leaves it alone without a move.
  void release() {
    final drag = _drag;
    if (drag == null) return;
    _playback.letGo(at: drag.hasMoved ? drag.position : null);
  }

  /// Leaves playback where it would be without the grab.
  void cancel() {
    if (_drag != null) _playback.letGo();
  }

  void _cancelIfAway() {
    if (!_appUse.isInUse) cancel();
  }

  // However the hold ended: let go here, or replaced by a new session.
  void _dropOnceLetGo() {
    if (_drag == null || _playback.isHeld) return;
    _drag = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _playback.removeListener(_dropOnceLetGo);
    _appUse.dispose();
    // The dot cancels its drag once it's gone, which may be after this.
    _drag = null;
    super.dispose();
  }
}
