import 'package:scaredy_cat/domain/due_jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';

/// Which jump scares have had their warning: every one at or before
/// [through]. A scare warns its lead time before it, so [through] runs ahead
/// of playback by the lead.
final class WarnedScares {
  const WarnedScares._(this.through);

  static const none = WarnedScares._(DueJumpScare.beforeStart);

  final Duration through;

  /// The scare to warn about at [position] with [lead], and the state after
  /// it, with through = max(through, position + lead).
  ({JumpScare? due, WarnedScares next}) check(
    JumpScareSchedule schedule, {
    required Duration position,
    required Duration lead,
  }) {
    final upTo = position + lead;
    final due = DueJumpScare.find(
      schedule,
      after: through,
      upTo: upTo,
      position: position,
    );
    return (due: due, next: _atLeast(upTo));
  }

  /// After moving forward to [position]: through = max(through, position),
  /// so scares at or before it never warn.
  WarnedScares movedForwardTo(Duration position) => _atLeast(position);

  /// After moving back to [position]: through = min(through, position +
  /// lead), so scares whose warning point is after [position] warn again.
  WarnedScares movedBackTo(Duration position, {required Duration lead}) {
    final limit = position + lead;
    return limit < through ? WarnedScares._(limit) : this;
  }

  /// Time from [elapsed] to the warning of each scare after [through],
  /// soonest first: scare.time - lead - elapsed.
  List<Duration> timesUntilWarnings(
    JumpScareSchedule schedule, {
    required Duration elapsed,
    required Duration lead,
  }) => schedule.inTimeOrder
      .where((scare) => scare.time > through)
      .map((scare) => scare.time - lead - elapsed)
      .toList(growable: false);

  WarnedScares _atLeast(Duration time) =>
      time > through ? WarnedScares._(time) : this;
}
