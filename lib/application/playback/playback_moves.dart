import 'package:flutter/foundation.dart';
import 'package:scaredy_cat/application/playback/holdable_playback.dart';
import 'package:scaredy_cat/application/playback/playback_readout.dart';
import 'package:scaredy_cat/application/warnings/scare_warnings.dart';
import 'package:scaredy_cat/domain/playback/playback_clock.dart';
import 'package:scaredy_cat/domain/playback/playback_range.dart';

/// Every way playback moves other than by its clock, and what a move does to
/// the warnings and the movie's end.
mixin PlaybackMoves on ChangeNotifier, PlaybackReadout
    implements HoldablePlayback {
  int _moveCount = 0;

  @protected
  PlaybackClock get clock;
  @protected
  ScareWarnings get warnings;

  @override
  PlaybackRange get range => session.timeline.range;
  @override
  bool get isHeld => session.isHeld;

  /// How often the viewer moved playback since the app opened.
  int get moveCount => _moveCount;

  /// Moves playback by [offset] if allowed, clamped to the range, and keeps
  /// it playing or paused; landing on the movie's end finishes it. Returns
  /// whether it moved.
  bool adjustBy(Duration offset) {
    final canMove = offset.isNegative ? canMoveBack : canMoveForward;
    if (isHeld || !canMove) return false;
    _moveCount++;
    final now = clock.elapsed;
    _move(from: now, to: range.shift(now, offset));
    return true;
  }

  @override
  bool hold() {
    if (isHeld) return true;
    if (!session.hold()) return false;
    notifyListeners();
    return true;
  }

  @override
  void letGo({Duration? at}) {
    if (!isHeld) return;
    session.letGo();
    // Nothing changed underneath, so there is nothing to catch up on.
    if (at == null && !clock.isRunning) return notifyListeners();
    if (at != null) _moveCount++;
    final now = clock.elapsed;
    _move(from: now, to: at ?? session.timeline.end.limit(now));
  }

  @protected
  void finishIfOver(Duration position) {
    if (session.finishIfOver(position)) clock.pause();
  }

  // [from] is read once by the caller: the clock runs on, so a second read
  // could make letting go in place look like a move back.
  void _move({required Duration from, required Duration to}) {
    clock.seekTo(to);
    session.checkUntil(to);
    to < from ? warnings.movedBackTo(to) : warnings.movedForwardTo(to);
    finishIfOver(to);
    // Before the check, so a scare whose notification this move cancels is
    // the app's again and warns at once if it's within the lead.
    notifyListeners();
    if (warnings.warnDueAt(to, warningSchedule)) notifyListeners();
  }
}
