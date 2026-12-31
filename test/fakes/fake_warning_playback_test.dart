import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

import 'fake_warning_playback.dart';
import 'scare_at.dart';

void main() {
  late FakeWarningPlayback playback;
  late List<(PlaybackStatus, Duration)> heard;

  setUp(() {
    playback = FakeWarningPlayback(
      movieWithTypedScares({30: JumpScareType.major, 60: JumpScareType.minor}),
    );
    heard = [];
    playback.addListener(
      () => heard.add((playback.status, playback.exactElapsed)),
    );
  });

  test('E-9: each helper notifies after changing state', () {
    playback.play();
    playback.moveTo(seconds(12));
    playback.pause();
    playback.finish();
    playback.reset();

    expect(heard, [
      (PlaybackStatus.playing, Duration.zero),
      (PlaybackStatus.playing, seconds(12)),
      (PlaybackStatus.paused, seconds(12)),
      (PlaybackStatus.finished, seconds(12)),
      (PlaybackStatus.notStarted, Duration.zero),
    ]);
  });

  test('E-9: settings and warned notify, and reset forgets warned', () {
    playback.leadTime = seconds(5);
    playback.scareFilter = ScareFilter.majorOnly;
    playback.warned = WarnedScares.none.movedForwardTo(seconds(30));

    expect(heard, hasLength(3));
    expect(playback.leadTime, seconds(5));
    expect(playback.warned.through, seconds(30));

    playback.reset();

    expect(playback.warned, WarnedScares.none);
  });

  test('the warning schedule applies the filter', () {
    List<Duration> times() =>
        playback.warningSchedule.inTimeOrder.map((s) => s.time).toList();

    expect(times(), [seconds(30), seconds(60)]);

    playback.scareFilter = ScareFilter.majorOnly;

    expect(times(), [seconds(30)]);
  });
}
