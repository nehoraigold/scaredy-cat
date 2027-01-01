import 'dart:async';

/// Runs saves one at a time, because storage doesn't promise to finish calls
/// in the order they were made. While one runs only the newest request waits,
/// so the last change always wins.
class LatestSave {
  Future<void> Function()? _waiting;
  bool _isRunning = false;

  void request(Future<void> Function() save) {
    _waiting = save;
    if (!_isRunning) unawaited(_runWaiting());
  }

  Future<void> _runWaiting() async {
    _isRunning = true;
    try {
      for (var save = _takeWaiting(); save != null; save = _takeWaiting()) {
        await save();
      }
    } finally {
      _isRunning = false;
    }
  }

  Future<void> Function()? _takeWaiting() {
    final save = _waiting;
    _waiting = null;
    return save;
  }
}
