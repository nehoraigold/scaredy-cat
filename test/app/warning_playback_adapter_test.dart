import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/app/warning_playback_adapter.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/scare_filter.dart';

import '../application/playback_rig.dart';
import '../fakes/scare_at.dart';

void main() {
  late PlaybackRig rig;
  late WarningPlaybackAdapter adapter;

  setUp(() {
    rig = PlaybackRig(
      movieWithTypedScares({30: JumpScareType.major, 60: JumpScareType.minor}),
    );
    adapter = WarningPlaybackAdapter(rig.controller);
  });

  void expectSameAsController() {
    final controller = rig.controller;
    expect(adapter.status, controller.status);
    expect(adapter.exactElapsed, controller.exactElapsed);
    expect(adapter.leadTime, controller.leadTime);
    expect(adapter.scareFilter, controller.scareFilter);
    expect(adapter.warned.through, controller.warned.through);
    expect(
      adapter.warningSchedule.inTimeOrder,
      controller.warningSchedule.inTimeOrder,
    );
  }

  test('AC-4: each getter matches the controller before and after changes', () {
    expectSameAsController();

    rig.leadTime.value = seconds(5);
    rig.playThrough([seconds(10), seconds(26)]);
    expect(rig.warnedTimes, [seconds(30)]);
    expectSameAsController();

    rig.controller.adjustBy(seconds(10));
    rig.scareFilter.value = ScareFilter.majorOnly;
    rig.controller.pause();
    expectSameAsController();
    expect(adapter.leadTime, seconds(5));
    expect(adapter.scareFilter, ScareFilter.majorOnly);
    expect(adapter.exactElapsed, seconds(36));
  });

  test('AC-5: a listener hears the controller until it is removed', () {
    var calls = 0;
    void listener() => calls++;

    adapter.addListener(listener);
    rig.controller.start();
    expect(calls, 1);

    adapter.removeListener(listener);
    rig.controller.pause();
    expect(calls, 1);
  });
}
