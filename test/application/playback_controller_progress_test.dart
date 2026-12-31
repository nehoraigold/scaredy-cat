import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';

import '../fakes/scare_at.dart';
import 'playback_rig.dart';

final _runtime = seconds(100);

/// Runtime 100 s, last scare 40 s.
final _withRuntime = movieWithScaresAt('R', [
  seconds(10),
  seconds(40),
], runtime: _runtime);

final _noRuntime = movieWithScaresAt('N', [seconds(10), seconds(40)]);

double _progress(PlaybackRig rig) => rig.controller.progress;

void main() {
  test('AC-4: at the last scare, progress is 0.4 of the runtime', () {
    final rig = PlaybackRig(_withRuntime)..playThrough([seconds(40)]);

    expect(_progress(rig), 0.4);
  });

  test('AC-5: progress is full on the tick the movie finishes', () {
    final rig = PlaybackRig(_withRuntime)..playThrough([_runtime]);

    expect(
      (_progress(rig), rig.controller.status),
      (1.0, PlaybackStatus.finished),
    );
  });

  test('AC-6: one second before the runtime, not full and not finished', () {
    final rig = PlaybackRig(_withRuntime)..playThrough([_runtime - seconds(1)]);

    expect(_progress(rig), lessThan(1));
    expect(rig.controller.status, PlaybackStatus.playing);
  });

  test('AC-7: with no runtime, progress stays full past the last scare', () {
    final rig = PlaybackRig(_noRuntime)
      ..playThrough([seconds(40), seconds(600)]);

    expect(_progress(rig), 1.0);
    expect(rig.controller.status, PlaybackStatus.playing);
  });

  test('AC-8: a paused bar stays frozen while the clock ticks', () {
    final rig = PlaybackRig(_withRuntime)..playThrough([seconds(30)]);
    rig.controller.pause();

    rig.clock.emitTick();

    expect(_progress(rig), 0.3);
  });

  test('AC-9: adjusting moves progress to the new elapsed / runtime', () {
    final movie = movieWithScaresAt('R', [_runtime], runtime: _runtime);
    final rig = PlaybackRig(movie)..playThrough([seconds(50)]);

    for (final (offset, expected) in [
      (seconds(15), 0.65),
      (seconds(30), 0.95),
      (-seconds(30), 0.65),
      (-seconds(15), 0.5),
    ]) {
      rig.controller.adjustBy(offset);
      expect(_progress(rig), expected);
    }
  });

  // #251 moved the limit from the last scare to the runtime.
  test('AC-10, #251 E-11: adjusting stops at the runtime, exactly full', () {
    final rig = PlaybackRig(_withRuntime)..playThrough([seconds(5)]);

    for (var i = 0; i < 5; i++) {
      rig.controller.adjustBy(seconds(30));
    }

    expect(rig.controller.elapsed, _runtime);
    expect(_progress(rig), 1.0);
    expect(rig.controller.status, PlaybackStatus.finished);
  });

  test('AC-10: with no runtime adjusting stops at the last scare', () {
    final rig = PlaybackRig(_noRuntime)..playThrough([seconds(5)]);

    for (var i = 0; i < 5; i++) {
      rig.controller.adjustBy(seconds(30));
    }

    expect(rig.controller.elapsed, seconds(40));
    expect(_progress(rig), 1.0);
  });

  test("AC-11: selecting another movie uses that movie's span", () {
    final rig = PlaybackRig(_withRuntime)..playThrough([seconds(20)]);
    expect(_progress(rig), 0.2);

    rig
      ..selection.value = movieWithScaresAt('B', [], runtime: seconds(40))
      ..playThrough([seconds(20)]);

    expect(_progress(rig), 0.5);
  });

  test('AC-12: with no movie selected, progress is full', () {
    expect(_progress(PlaybackRig()), 1.0);
  });

  test('EC-6: progress starts at 0 with and without a runtime', () {
    expect(_progress(PlaybackRig(_withRuntime)), 0.0);
    expect(_progress(PlaybackRig(_noRuntime)), 0.0);
  });

  test('EC-7: paused at the last scare, then resumed to the end', () {
    final rig = PlaybackRig(_withRuntime)..playThrough([seconds(40)]);
    rig.controller.pause();
    expect(_progress(rig), 0.4);

    rig.playThrough([_runtime]);

    expect(_progress(rig), 1.0);
    expect(rig.controller.status, PlaybackStatus.finished);
  });

  test('EC-8: rapid toggles and adjusts keep progress on the clock', () {
    final rig = PlaybackRig(_withRuntime)..playThrough([seconds(15)]);

    for (var i = 0; i < 10; i++) {
      rig.controller
        ..toggle()
        ..adjustBy(i.isEven ? seconds(15) : -seconds(15));
      rig.clock.tickAt(rig.clock.elapsed + const Duration(milliseconds: 400));
      final elapsed = rig.clock.elapsed;
      expect(_progress(rig), elapsed.inSeconds / _runtime.inSeconds);
    }
  });
}
