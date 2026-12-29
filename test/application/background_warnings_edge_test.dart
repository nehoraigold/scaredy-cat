import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warned_scares.dart';

import '../fakes/scare_at.dart';
import 'background_warnings_rig.dart';

void main() {
  test('AC-32: rapid hide and show ends right, with no duplicates', () {
    final rig = BackgroundWarningsRig([seconds(10), seconds(60)]);
    rig.playback.play();
    for (var i = 0; i < 10; i++) {
      rig.visibility.hide();
      rig.visibility.show();
    }

    expect(rig.scheduler.pending, isEmpty);
    final calls = rig.scheduler.calls.skip(1).toList();
    expect(calls, hasLength(20));
    for (var i = 0; i < calls.length; i++) {
      expect(calls[i] == null, i.isOdd, reason: 'call $i');
    }

    rig.visibility.hide();
    expect(rig.scheduler.pending, rig.momentsOf([seconds(10), seconds(60)]));
  });

  group('AC-33: boundaries never schedule a due or past scare', () {
    void expectAllFuture(BackgroundWarningsRig rig) {
      for (final time in rig.scheduler.pending) {
        expect(time.isAfter(rig.now), isTrue, reason: '$time');
      }
    }

    test('a scare at 0:00:00 when hiding at the start', () {
      final rig = BackgroundWarningsRig([Duration.zero, seconds(30)]);
      rig.playback.play();
      rig.visibility.hide();

      expect(rig.scheduler.pending, rig.momentsOf([seconds(30)]));
      expectAllFuture(rig);
    });

    test('a scare exactly at the paused position', () {
      final rig = BackgroundWarningsRig([seconds(10), seconds(30)]);
      rig.playback.play();
      rig.tickAt(seconds(10));
      rig.playback.warned = WarnedScares.none.movedForwardTo(seconds(10));
      rig.playback.pause();
      rig.visibility.hide();
      rig.playback.play();

      expect(rig.scheduler.pending, rig.momentsOf([seconds(30)]));
      expectAllFuture(rig);
    });

    test('a scare due now is dropped even if not yet warned', () {
      final rig = BackgroundWarningsRig([seconds(10), seconds(30)]);
      rig.playback.play();
      rig.tickAt(seconds(10));
      rig.visibility.hide();

      expect(rig.scheduler.pending, rig.momentsOf([seconds(30)]));
    });
  });

  test('AC-34: a movie with no scares schedules nothing, and never fails', () {
    final rig = BackgroundWarningsRig(const []);
    rig.playback.play();
    rig.visibility.hide();
    rig.tickAt(seconds(30));

    expect(rig.scheduler.pending, isEmpty);
  });

  test('AC-35: a wall clock jump while hidden gives no catch-up buzz', () {
    final rig = BackgroundWarningsRig([seconds(30), seconds(900)]);
    rig.playback.play();
    rig.tickAt(seconds(5));
    rig.visibility.hide();
    // The device slept: wall time and playback both moved 10 minutes.
    rig.tickAt(seconds(605));

    expect(rig.scheduler.scheduled, hasLength(1));

    rig.visibility.show();

    expect(rig.scheduler.calls.last, isNull);
  });

  test('a small drift between the clocks is not taken for a seek', () {
    final rig = BackgroundWarningsRig([seconds(30)]);
    rig.playback.play();
    rig.visibility.hide();
    rig.now = rig.now.add(const Duration(milliseconds: 400));
    rig.tickAt(seconds(1));

    expect(rig.scheduler.scheduled, hasLength(1));
  });
}
