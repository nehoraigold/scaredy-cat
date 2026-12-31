import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_plan.dart';

import '../fakes/scare_at.dart';
import 'background_warnings_rig.dart';

void main() {
  test('AC-7: a reset, by choosing another movie, cancels for good', () {
    final rig = BackgroundWarningsRig([seconds(10), seconds(60)]);
    rig.playback.play();
    rig.appUse.leave();
    rig.playback.reset();

    expect(rig.scheduler.calls.last, isNull);

    rig.appUse.comeBack();
    rig.appUse.leave();

    expect(rig.scheduler.scheduled, hasLength(1));
  });

  test('AC-7: ending a finished movie schedules nothing', () {
    final rig = BackgroundWarningsRig([seconds(10)]);
    rig.playback.play();
    rig.tickAt(seconds(20));
    rig.playback.finish();
    rig.playback.reset();
    rig.appUse.leave();

    expect(rig.scheduler.scheduled, isEmpty);
  });

  test('AC-8: the movie finishing while hidden cancels', () {
    final rig = BackgroundWarningsRig([seconds(10)]);
    rig.playback.play();
    rig.appUse.leave();
    rig.tickAt(seconds(20));
    rig.playback.finish();

    expect(rig.scheduler.calls.last, isNull);
    expect(rig.scheduler.cancelCount, 1);
  });

  test('AC-9, #402: dispose leaves the warnings pending, lets go of both '
      'sources, and is final', () {
    final rig = BackgroundWarningsRig([seconds(10), seconds(60)]);
    rig.playback.play();
    rig.appUse.leave();
    rig.warnings.dispose();

    expect(rig.scheduler.pending, hasLength(2));
    expect(rig.scheduler.cancelCount, 0);
    expect(rig.appUse.isDisposed, isTrue);
    expect(rig.playback.isListenedTo, isFalse);

    final callsAfterDispose = rig.scheduler.calls.length;
    rig.playback.pause();
    rig.playback.play();
    rig.appUse.comeBack();
    rig.appUse.leave();
    rig.warnings.dispose();

    expect(rig.scheduler.calls, hasLength(callsAfterDispose));
  });

  test('AC-14: 100 scares schedule only the 63 soonest', () {
    final scareTimes = [for (var i = 1; i <= 100; i++) seconds(i * 10)];
    final rig = BackgroundWarningsRig(scareTimes);
    rig.playback.play();
    rig.appUse.leave();

    expect(rig.scheduler.pending, hasLength(BackgroundWarningPlan.maxPending));
    expect(
      rig.scheduler.pending,
      rig.momentsOf(scareTimes.take(BackgroundWarningPlan.maxPending).toList()),
    );
  });
}
