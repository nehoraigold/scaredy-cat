import 'package:scaredy_cat/application/diagnostics/usage_source.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/application/playback/timer_activity.dart';
import 'package:scaredy_cat/domain/diagnostics/timer_action.dart';
import 'package:scaredy_cat/domain/diagnostics/usage_event.dart';

typedef _Activity = ({PlaybackStatus status, int starts, int moves});

/// Turns changes of the timer into events. Playback never says why it
/// notifies, so this compares it with the last time.
class TimerUsage implements UsageSource {
  TimerUsage(this._timer) : _last = _read(_timer) {
    _timer.addListener(_compare);
  }

  final TimerActivity _timer;
  _Activity _last;
  void Function(UsageEvent event)? _onEvent;

  @override
  set onEvent(void Function(UsageEvent event) listener) => _onEvent = listener;

  void _compare() {
    final before = _last;
    final now = _last = _read(_timer);
    for (final action in _actionsBetween(before, now)) {
      _onEvent?.call(UsageEvent.timer(action));
    }
  }

  // A move that ends the movie comes before the end it causes.
  static List<TimerAction> _actionsBetween(_Activity before, _Activity now) => [
    if (now.starts > before.starts) TimerAction.started,
    if (now.moves > before.moves) TimerAction.adjusted,
    if (now.status != before.status) ?_statusChange(before.status, now.status),
  ];

  // A restored session becomes paused without having played.
  static TimerAction? _statusChange(PlaybackStatus from, PlaybackStatus to) =>
      switch (to) {
        PlaybackStatus.finished => TimerAction.finished,
        PlaybackStatus.paused when from == PlaybackStatus.playing =>
          TimerAction.paused,
        _ => null,
      };

  static _Activity _read(TimerActivity timer) =>
      (status: timer.status, starts: timer.startCount, moves: timer.moveCount);

  @override
  void dispose() {
    _onEvent = null;
    _timer.removeListener(_compare);
  }
}
