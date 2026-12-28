import 'package:scaredy_cat/domain/one_shot_timer.dart';

/// A timer that fires only when the test calls [fire].
class FakeOneShotTimer implements OneShotTimer {
  void Function()? _action;
  Duration? _delay;
  int _startCount = 0;

  /// The delay of the last [start], even after it fired or was cancelled.
  Duration? get delay => _delay;

  bool get isPending => _action != null;

  int get startCount => _startCount;

  @override
  void start(Duration delay, void Function() action) {
    _delay = delay;
    _action = action;
    _startCount++;
  }

  @override
  void cancel() => _action = null;

  /// Runs the pending action once, as the real timer would. Does nothing if
  /// none is pending.
  void fire() {
    final action = _action;
    _action = null;
    action?.call();
  }
}
