import 'package:scaredy_cat/domain/jump_scare.dart';

/// A movie's jump scares in time order.
final class JumpScareSchedule {
  /// The backend promises no order, so the schedule sorts its own copy.
  JumpScareSchedule(Iterable<JumpScare> jumpScares)
    : _jumpScares = List.unmodifiable(
        jumpScares.toList()..sort((a, b) => a.time.compareTo(b.time)),
      );

  static final empty = JumpScareSchedule(const []);

  final List<JumpScare> _jumpScares;

  /// Every jump scare, in time order. The list can't be modified.
  List<JumpScare> get inTimeOrder => _jumpScares;

  /// Jump scares with `after < time <= upTo`, in time order.
  List<JumpScare> dueBetween({
    required Duration after,
    required Duration upTo,
  }) => _jumpScares
      .where((scare) => scare.time > after && scare.time <= upTo)
      .toList(growable: false);

  /// The first jump scare with `time > elapsed`, or null.
  JumpScare? nextAfter(Duration elapsed) {
    for (final scare in _jumpScares) {
      if (scare.time > elapsed) return scare;
    }
    return null;
  }

  /// The time from [elapsed] to each jump scare after it, soonest first. A
  /// scare exactly at [elapsed] is due, not upcoming, as in [nextAfter].
  List<Duration> timesUntilUpcoming(Duration elapsed) => _jumpScares
      .where((scare) => scare.time > elapsed)
      .map((scare) => scare.time - elapsed)
      .toList(growable: false);

  /// The last jump scare's time, or zero when there are none. `MovieEnd`
  /// decides when a movie is over, `PlaybackRange` where adjusting stops, and
  /// `ProgressSpan` where the progress bar ends.
  Duration get end =>
      _jumpScares.isEmpty ? Duration.zero : _jumpScares.last.time;
}
