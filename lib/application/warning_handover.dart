import 'package:scaredy_cat/domain/background_warning_plan.dart';
import 'package:scaredy_cat/domain/scare_filter.dart';

/// One set of warnings given to notifications: what they were planned from,
/// and which of them are really pending.
class WarningHandover {
  WarningHandover({
    required this.start,
    required this.leadTime,
    required this.scareFilter,
  });

  /// A smaller shift of the movie's start is the playback and wall clocks
  /// drifting apart, not a seek, and is below a notification's precision.
  static const seekTolerance = Duration(seconds: 1);

  /// When the movie started by the wall clock.
  final DateTime start;
  final Duration leadTime;
  final ScareFilter scareFilter;

  /// When each scheduled warning fires. Empty until the scheduler answers.
  Set<DateTime> warningTimes = const {};

  /// Whether [other] would plan the same warnings.
  bool matches(WarningHandover other) =>
      other.start.difference(start).abs() < seekTolerance &&
      other.leadTime == leadTime &&
      other.scareFilter == scareFilter;

  /// The time in the movie of each scare handed over.
  Set<Duration> get scareTimes => warningTimes.map(_scareTimeOf).toSet();

  /// The [scareTimes] whose warning hasn't fired by [now].
  Set<Duration> unfiredAt(DateTime now) => warningTimes
      .where((time) => !BackgroundWarningPlan.hasFired(time, now: now))
      .map(_scareTimeOf)
      .toSet();

  Duration _scareTimeOf(DateTime time) => time.difference(start) + leadTime;
}
