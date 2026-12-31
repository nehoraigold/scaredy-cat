import 'dart:async';

import 'package:scaredy_cat/domain/playback/one_shot_timer.dart';

/// A [OneShotTimer] on a `dart:async` [Timer].
class AsyncOneShotTimer implements OneShotTimer {
  Timer? _timer;

  @override
  void start(Duration delay, void Function() action) {
    cancel();
    _timer = Timer(delay, action);
  }

  @override
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}
