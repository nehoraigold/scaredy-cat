import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import 'background_warnings_rig.dart';

final _scares = [seconds(10), seconds(60), seconds(300)];

void main() {
  late BackgroundWarningsRig rig;

  setUp(() => rig = BackgroundWarningsRig(_scares));

  test('AC-10: construction cancels leftovers exactly once', () {
    expect(rig.scheduler.calls, [null]);
  });

  test('AC-1: hiding while playing schedules each upcoming scare', () {
    rig.playback.play();
    rig.tickAt(seconds(5));
    rig.visibility.hide();

    expect(rig.scheduler.calls.last, [
      rig.now.add(seconds(5)),
      rig.now.add(seconds(55)),
      rig.now.add(seconds(295)),
    ]);
  });

  test('AC-2: playing in the foreground schedules nothing', () {
    rig.playback.play();
    for (var second = 1; second <= 120; second++) {
      rig.tickAt(seconds(second));
    }

    expect(rig.scheduler.scheduled, isEmpty);
    expect(rig.scheduler.calls, [null]);
  });

  test('AC-3: coming back on screen cancels everything pending', () {
    rig.playback.play();
    rig.visibility.hide();
    rig.visibility.show();

    expect(rig.scheduler.calls.last, isNull);
    expect(rig.scheduler.pending, isEmpty);
  });

  test('AC-4: ticks while hidden never reschedule', () {
    rig.playback.play();
    rig.visibility.hide();
    for (var second = 1; second <= 100; second++) {
      rig.tickAt(seconds(second));
    }

    expect(rig.scheduler.scheduled, hasLength(1));
  });

  group('AC-5: start, resume and seek', () {
    test('hiding after start schedules from the start', () {
      rig.playback.play();
      rig.visibility.hide();

      expect(rig.scheduler.pending, rig.momentsOf(_scares));
    });

    test('hiding after a resume schedules from the paused position', () {
      rig.playback.play();
      rig.tickAt(seconds(20));
      rig.playback.pause();
      rig.wait(seconds(90));
      rig.playback.play();
      rig.visibility.hide();

      expect(
        rig.scheduler.pending,
        rig.momentsOf([seconds(60), seconds(300)], from: seconds(20)),
      );
    });

    test('hiding after a seek schedules only scares after it', () {
      rig.playback.play();
      rig.tickAt(seconds(5));
      rig.playback.moveTo(seconds(35));
      rig.visibility.hide();

      expect(
        rig.scheduler.pending,
        rig.momentsOf([seconds(60), seconds(300)], from: seconds(35)),
      );
    });

    test('a seek while hidden replaces the pending warnings', () {
      rig.playback.play();
      rig.tickAt(seconds(5));
      rig.visibility.hide();
      rig.playback.moveTo(Duration.zero);

      expect(rig.scheduler.scheduled, hasLength(2));
      expect(
        rig.scheduler.pending,
        rig.momentsOf(_scares, from: Duration.zero),
      );
    });
  });

  group('AC-6: pause', () {
    test('pausing while hidden cancels, and resuming reschedules', () {
      rig.playback.play();
      rig.tickAt(seconds(20));
      rig.visibility.hide();
      rig.playback.pause();

      expect(rig.scheduler.calls.last, isNull);

      rig.wait(seconds(45));
      rig.playback.play();

      expect(
        rig.scheduler.pending,
        rig.momentsOf([seconds(60), seconds(300)], from: seconds(20)),
      );
    });

    test('hiding while paused schedules nothing', () {
      rig.playback.play();
      rig.playback.pause();
      rig.visibility.hide();

      expect(rig.scheduler.scheduled, isEmpty);
    });
  });
}
