import 'package:scaredy_cat/domain/due_jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';

/// Which jump scares the app no longer warns about: every one at or before
/// [through], and those a notification warns about instead. A scare warns its
/// lead time before it, so [through] runs ahead of playback by the lead.
final class WarnedScares {
  const WarnedScares._(this.through, this.byNotification);

  /// The state an earlier run of the app saved.
  WarnedScares.restored({
    required this.through,
    required Set<Duration> byNotification,
  }) : byNotification = Set.unmodifiable(byNotification);

  static const none = WarnedScares._(DueJumpScare.beforeStart, {});

  final Duration through;

  /// The times of the scares that notifications warn, or have warned, about.
  final Set<Duration> byNotification;

  /// The scare to warn about at [position] with [lead], and the state after
  /// it, with through = max(through, position + lead). A scare left to a
  /// notification is never due.
  ({JumpScare? due, WarnedScares next}) check(
    JumpScareSchedule schedule, {
    required Duration position,
    required Duration lead,
  }) {
    final upTo = position + lead;
    final due = DueJumpScare.find(
      schedule.where(_isLeftToApp),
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
  /// lead), so scares whose warning point is after [position] warn again,
  /// even those a notification already warned about.
  WarnedScares movedBackTo(Duration position, {required Duration lead}) {
    final limit = position + lead;
    final kept = byNotification.where((time) => time <= limit).toSet();
    if (limit >= through && kept.length == byNotification.length) return this;
    return WarnedScares._(
      limit < through ? limit : through,
      Set.unmodifiable(kept),
    );
  }

  /// Leaves the scares at exactly [scareTimes] to notifications, replacing
  /// the earlier set.
  WarnedScares withNotifications(Set<Duration> scareTimes) =>
      WarnedScares._(through, Set.unmodifiable(scareTimes));

  /// Time from [elapsed] to the warning of each scare after [through] that
  /// isn't left to a notification, soonest first: scare.time - lead - elapsed.
  List<Duration> timesUntilWarnings(
    JumpScareSchedule schedule, {
    required Duration elapsed,
    required Duration lead,
  }) => schedule.inTimeOrder
      .where((scare) => scare.time > through && _isLeftToApp(scare))
      .map((scare) => scare.time - lead - elapsed)
      .toList(growable: false);

  /// Whether the app has the same scares of [schedule] left to warn about.
  /// Compares the next scare, because [through] moves on at every tick.
  bool leavesSameScaresAs(WarnedScares other, JumpScareSchedule schedule) =>
      schedule.nextAfter(through)?.time ==
          schedule.nextAfter(other.through)?.time &&
      other.byNotification.length == byNotification.length &&
      other.byNotification.containsAll(byNotification);

  bool _isLeftToApp(JumpScare scare) => !byNotification.contains(scare.time);

  WarnedScares _atLeast(Duration time) =>
      time > through ? WarnedScares._(time, byNotification) : this;
}
