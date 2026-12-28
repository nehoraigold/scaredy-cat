import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/background_warning_plan.dart';

import '../fakes/scare_at.dart';
import 'background_warnings_rig.dart';

void main() {
  test('AC-7: a reset, by choosing another movie, cancels for good', () {
    final rig = BackgroundWarningsRig([seconds(10), seconds(60)]);
    rig.playback.controller.start();
    rig.visibility.hide();
    rig.playback.selection.value = movieWithScaresAt('Other', [seconds(30)]);

    expect(rig.scheduler.calls.last, isNull);

    rig.visibility.show();
    rig.visibility.hide();

    expect(rig.scheduler.scheduled, hasLength(1));
  });

  test('AC-7: ending a finished movie schedules nothing', () {
    final rig = BackgroundWarningsRig([seconds(10)], runtime: seconds(20));
    rig.playback.controller.start();
    rig.tickAt(seconds(20));
    rig.playback.selection.value = null;
    rig.visibility.hide();

    expect(rig.scheduler.scheduled, isEmpty);
  });

  test('AC-8: the movie finishing while hidden cancels', () {
    final rig = BackgroundWarningsRig([seconds(10)], runtime: seconds(20));
    rig.playback.controller.start();
    rig.visibility.hide();
    rig.tickAt(seconds(21));

    expect(rig.scheduler.calls.last, isNull);
    expect(rig.scheduler.cancelCount, 2);
  });

  test('AC-9: dispose cancels, lets go of both sources, and is final', () {
    final rig = BackgroundWarningsRig([seconds(10), seconds(60)]);
    rig.playback.controller.start();
    rig.visibility.hide();
    rig.warnings.dispose();

    expect(rig.scheduler.calls.last, isNull);
    expect(rig.visibility.isDisposed, isTrue);

    final callsAfterDispose = rig.scheduler.calls.length;
    rig.playback.controller.pause();
    rig.playback.controller.start();
    rig.visibility.show();
    rig.visibility.hide();
    rig.warnings.dispose();

    expect(rig.scheduler.calls, hasLength(callsAfterDispose));
  });

  test('AC-14: 100 scares schedule only the 64 soonest', () {
    final scareTimes = [for (var i = 1; i <= 100; i++) seconds(i * 10)];
    final rig = BackgroundWarningsRig(scareTimes);
    rig.playback.controller.start();
    rig.visibility.hide();

    expect(rig.scheduler.pending, hasLength(BackgroundWarningPlan.maxPending));
    expect(
      rig.scheduler.pending,
      rig.momentsOf(scareTimes.take(BackgroundWarningPlan.maxPending).toList()),
    );
  });
}
