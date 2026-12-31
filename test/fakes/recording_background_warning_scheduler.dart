import 'dart:async';

import 'package:scaredy_cat/domain/warnings/background_warning_scheduler.dart';

/// One call to a [BackgroundWarningScheduler]: a list of times for
/// `scheduleAt`, or null for `cancelAll`.
typedef SchedulerCall = List<DateTime>?;

/// Records every call, in order, and keeps what would be pending. It
/// schedules every time and answers at once, unless a test sets [accept],
/// [holdsAnswers] or [heldTakeBack].
class RecordingBackgroundWarningScheduler
    implements BackgroundWarningScheduler {
  /// Every `scheduleAt` and `cancelAll`. `takeBackAll` is in
  /// [takeBackCount].
  final calls = <SchedulerCall>[];

  /// The times the last call left pending.
  List<DateTime> pending = const [];

  /// Picks which of the times asked for end up pending.
  Iterable<DateTime> Function(List<DateTime> times) accept = _acceptAll;

  /// Holds every answer back until [answer], as a permission prompt does.
  bool holdsAnswers = false;
  final _held = <Completer<Set<DateTime>>>[];

  /// Replaces the count `takeBackAll` answers, which is null when the plugin
  /// fails. Otherwise it answers how many are [pending].
  int? Function()? undelivered;

  /// When set, `takeBackAll` answers only once this completes.
  Completer<void>? heldTakeBack;
  int takeBackCount = 0;

  Iterable<List<DateTime>> get scheduled => calls.nonNulls;

  int get cancelCount => calls.where((call) => call == null).length;

  /// Answers the held call at [index], oldest first, with [times].
  void answer(int index, Iterable<DateTime> times) =>
      _held[index].complete(times.toSet());

  @override
  Future<Set<DateTime>> scheduleAt(List<DateTime> times) {
    calls.add(List.of(times));
    pending = accept(times).toList();
    if (!holdsAnswers) return Future.value(pending.toSet());
    final answer = Completer<Set<DateTime>>();
    _held.add(answer);
    return answer.future;
  }

  @override
  void cancelAll() {
    calls.add(null);
    pending = const [];
  }

  @override
  Future<int?> takeBackAll() async {
    takeBackCount++;
    final undelivered = this.undelivered;
    final answer = undelivered == null ? pending.length : undelivered();
    pending = const [];
    await heldTakeBack?.future;
    return answer;
  }

  static Iterable<DateTime> _acceptAll(List<DateTime> times) => times;
}
