import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/warnings/warned_scares.dart';

import '../fakes/scare_at.dart';
import 'playback_warnings_seam.dart';

const _tenMinutes = Duration(minutes: 10);

final _movie = movieWithScaresAt('A', [seconds(60)], runtime: _tenMinutes);

PlaybackWarningsSeam _playingAt(Duration elapsed) =>
    PlaybackWarningsSeam(_movie)..playFrom(elapsed);

void main() {
  test('AC-18: a tick checks at the clock time with the schedule, and a '
      'warning notifies within the same second', () {
    final seam = _playingAt(seconds(5));
    final before = seam.notifications;

    seam.warnings.warnsNext = true;
    seam.clock.tickAt(seconds(5) + const Duration(milliseconds: 300));

    expect(seam.warnings.calls, ['warnDueAt 0:00:05.300000']);
    expect(seam.warnings.lastSchedule, same(seam.controller.warningSchedule));
    expect(seam.notifications, before + 1);
  });

  test('AC-19: the check at the end comes before finishing', () {
    final seam = _playingAt(seconds(5));
    PlaybackStatus? statusAtCheck;
    seam.warnings
      ..warnsNext = true
      ..onWarnDueAt = () => statusAtCheck = seam.controller.status;

    seam.clock.tickAt(_tenMinutes);

    expect(statusAtCheck, PlaybackStatus.playing);
    expect(seam.controller.status, PlaybackStatus.finished);
  });

  test('AC-20: moving back moves warnings back, then checks', () {
    final seam = _playingAt(seconds(100));

    seam.controller.adjustBy(seconds(-15));

    expect(seam.warnings.calls, [
      'movedBackTo 0:01:25.000000',
      'warnDueAt 0:01:25.000000',
    ]);
  });

  test('AC-20: moving forward moves warnings forward, then checks', () {
    final seam = _playingAt(seconds(100));

    seam.controller.adjustBy(seconds(30));

    expect(seam.warnings.calls, [
      'movedForwardTo 0:02:10.000000',
      'warnDueAt 0:02:10.000000',
    ]);
  });

  test('AC-20: a blocked move calls neither', () {
    final seam = _playingAt(Duration.zero);
    expect(seam.controller.canMoveBack, isFalse);

    seam.controller.adjustBy(seconds(-15));
    final notStarted = PlaybackWarningsSeam(_movie)..warnings.calls.clear();
    notStarted.controller.adjustBy(seconds(30));

    expect(seam.warnings.calls, isEmpty);
    expect(notStarted.warnings.calls, isEmpty);
  });

  test('AC-21: each new selection resets once; the same movie does not', () {
    final seam = PlaybackWarningsSeam()..selected = _movie;
    expect(seam.warnings.calls, ['reset']);

    seam.renotifySelection();
    expect(seam.warnings.calls, ['reset']);

    seam
      ..selected = movieWithScaresAt('B', [seconds(5)])
      ..selected = null;
    expect(seam.warnings.calls, ['reset', 'reset', 'reset']);
  });

  test('AC-22: leadTime and warned come from the warnings', () {
    final seam = PlaybackWarningsSeam(_movie);
    final warned = WarnedScares.none.movedForwardTo(seconds(42));
    seam.warnings
      ..leadTime = seconds(5)
      ..warned = warned;

    expect(seam.controller.leadTime, seconds(5));
    expect(seam.controller.warned, same(warned));
  });

  test('AC-23: a warnings change notifies once; after dispose it does not '
      'throw and nothing listens', () {
    final seam = PlaybackWarningsSeam(_movie);
    final before = seam.notifications;

    seam.warnings.changeLead();
    expect(seam.notifications, before + 1);

    seam.controller.dispose();
    expect(seam.warnings.changeLead, returnsNormally);
    expect(seam.warnings.isListenedTo, isFalse);
  });

  test('#419: leaving scares to notifications reaches the warnings and '
      'notifies once', () {
    final seam = _playingAt(seconds(5));
    final before = seam.notifications;

    seam.controller.leaveToNotifications({seconds(60)});

    expect(seam.warnings.calls, ['leaveToNotifications 0:01:00.000000']);
    expect(seam.notifications, before + 1);
  });

  test('AC-24: a late tick after dispose does not check', () {
    final seam = _playingAt(seconds(5));

    seam.controller.dispose();
    seam.clock.emitTick();

    expect(seam.warnings.calls, isEmpty);
  });
}
