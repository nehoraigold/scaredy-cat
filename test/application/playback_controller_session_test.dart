import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

final _short = movieWithScaresAt('Short', [seconds(5)], runtime: seconds(10));
final _other = movieWithScaresAt('Other', [seconds(5)], runtime: seconds(60));

PlaybackRig _finishedRig() =>
    PlaybackRig(_short)..playThrough([seconds(5), seconds(10)]);

void main() {
  test('AC-14: a new movie after finishing gets a fresh session', () {
    final rig = _finishedRig();
    expect(rig.controller.status, PlaybackStatus.finished);
    final notifications = rig.notifications;

    rig.selection.value = _other;

    expect(rig.notifications, greaterThan(notifications));
    expect(rig.controller.status, PlaybackStatus.notStarted);
    expect(rig.controller.exactElapsed, Duration.zero);
    rig.playThrough([seconds(5)]);
    expect(rig.warnedTimes, [seconds(5), seconds(5)]);
    expect(rig.controller.status, PlaybackStatus.playing);
  });

  test('AC-19: a tick after finishing neither notifies nor restarts', () {
    final rig = _finishedRig();
    final notifications = rig.notifications;

    rig.clock.emitTick();

    expect(rig.notifications, notifications);
    expect(rig.controller.isPlaying, isFalse);
    expect(rig.controller.status, PlaybackStatus.finished);
  });
}
