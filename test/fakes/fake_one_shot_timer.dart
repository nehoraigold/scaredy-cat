import 'package:scaredy_cat/domain/playback/one_shot_timer.dart';

/// A [OneShotTimer] that fires only when the test says so.
class FakeOneShotTimer implements OneShotTimer {
  void Function()? _action;

  /// Every delay [start] was called with, in order.
  final List<Duration> delays = [];

  bool get isPending => _action != null;

  /// How many times [start] was called.
  int get startCount => delays.length;

  @override
  void start(Duration delay, void Function() action) {
    delays.add(delay);
    _action = action;
  }

  @override
  void cancel() => _action = null;

  /// Runs the pending action, if any, as the delay passing would.
  void fire() {
    final action = _action;
    _action = null;
    action?.call();
  }
}
