import 'dart:async';

import 'package:scaredy_cat/domain/warnings/warning_test_deadline.dart';

/// Counts down to a sent test's deadline. Reads the wall clock on every tick,
/// never counting ticks, because iOS suspends timers while the app is hidden.
class WarningTestCountdown {
  WarningTestCountdown({required this._now, required this._onTick});

  static const _tick = Duration(seconds: 1);

  final DateTime Function() _now;
  final void Function({required bool secondChanged}) _onTick;
  WarningTestDeadline? _deadline;
  Timer? _ticker;
  int _secondsLeft = 0;

  /// Seconds left as of the last tick; 0 while stopped.
  int get secondsLeft => _secondsLeft;

  /// Whether the deadline is over by now; false while stopped.
  bool get hasPassed => _deadline?.hasPassed(_now()) ?? false;

  /// Whether the deadline is [lead] or less away; false while stopped.
  bool isWithin(Duration lead) => _deadline?.isWithin(lead, _now()) ?? false;

  void start(WarningTestDeadline deadline) {
    stop();
    _deadline = deadline;
    _secondsLeft = deadline.secondsLeft(_now());
    _ticker = Timer.periodic(_tick, (_) => _update(deadline));
  }

  void stop() {
    _ticker?.cancel();
    _ticker = null;
    _deadline = null;
    _secondsLeft = 0;
  }

  void _update(WarningTestDeadline deadline) {
    final previous = _secondsLeft;
    _secondsLeft = deadline.secondsLeft(_now());
    _onTick(secondChanged: _secondsLeft != previous);
  }
}
