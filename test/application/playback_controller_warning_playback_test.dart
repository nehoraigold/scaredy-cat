import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/warnings/warning_playback.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

void main() {
  late PlaybackRig rig;
  late WarningPlayback playback;

  setUp(() {
    rig = PlaybackRig(
      movieWithTypedScares({30: JumpScareType.major, 60: JumpScareType.minor}),
    );
    playback = rig.controller;
  });

  void expectSameAsController() {
    final controller = rig.controller;
    expect(playback.status, controller.status);
    expect(playback.exactElapsed, controller.exactElapsed);
    expect(playback.leadTime, controller.leadTime);
    expect(playback.scareFilter, controller.scareFilter);
    expect(playback.warned.through, controller.warned.through);
    expect(
      playback.warningSchedule.inTimeOrder,
      controller.warningSchedule.inTimeOrder,
    );
  }

  test('AC-3: as WarningPlayback, each getter matches the controller', () {
    expectSameAsController();

    rig.leadTime.value = seconds(5);
    rig.playThrough([seconds(10), seconds(26)]);
    expect(rig.warnedTimes, [seconds(30)]);
    expectSameAsController();

    rig.controller.adjustBy(seconds(10));
    rig.scareFilter.value = ScareFilter.majorOnly;
    rig.controller.pause();
    expectSameAsController();
    expect(playback.leadTime, seconds(5));
    expect(playback.scareFilter, ScareFilter.majorOnly);
    expect(playback.exactElapsed, seconds(36));
  });

  test('AC-4: a WarningPlayback listener hears changes until removed', () {
    var calls = 0;
    void listener() => calls++;

    playback.addListener(listener);
    rig.controller.start();
    expect(calls, 1);

    playback.removeListener(listener);
    rig.controller.pause();
    expect(calls, 1);
  });
}
