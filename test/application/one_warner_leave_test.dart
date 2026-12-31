import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';
import 'package:scaredy_cat/domain/warnings/scare_filter.dart';

import '../fakes/scare_at.dart';
import 'one_warner_rig.dart';

const _runtime = Duration(minutes: 10);

void main() {
  test('#419 AC-4: leaving leaves the major scares pending at the lead time, '
      'and no minor one ever warns', () async {
    final rig = OneWarnerRig(
      movie: movieWithTypedScares({
        100: JumpScareType.major,
        150: JumpScareType.minor,
        200: JumpScareType.major,
      }),
      lead: seconds(30),
      filter: ScareFilter.majorOnly,
    )..playTo(seconds(10));
    final leftAt = rig.wallClock.current;

    await rig.leave();

    expect(rig.scheduler.pending, [
      leftAt.add(seconds(60)),
      leftAt.add(seconds(160)),
    ]);

    rig.tickThrough([seconds(70), seconds(120), seconds(170), seconds(200)]);
    expect(rig.alerted, isEmpty);
  });

  test('#419 AC-5: a scare the app already warned about is not scheduled', () {
    final rig = OneWarnerRig()
      ..playTo(warningA)
      ..tickAt(seconds(95));
    expect(rig.alerted, [scareA]);

    rig.appUse.leave();

    expect(rig.pending, [scareB]);
  });

  group(
    '#419 AC-6: with nothing to warn about, leaving leaves none pending',
    () {
      final states = <String, void Function(OneWarnerRig)>{
        'not started': (_) {},
        'paused': (rig) => rig
          ..playTo(seconds(30))
          ..playback.pause(),
        'finished': (rig) => rig.playTo(_runtime),
        'ended with End movie': (rig) => rig
          ..playTo(seconds(30))
          ..selection.value = null,
        'after the last warning': (rig) => rig
          ..playTo(warningB)
          ..tickAt(scareB),
      };
      for (final MapEntry(key: name, value: reach) in states.entries) {
        test(name, () async {
          final rig = OneWarnerRig(
            movie: movieWithScaresAt('Movie', [
              scareA,
              scareB,
            ], runtime: _runtime),
          );
          reach(rig);

          await rig.leave();

          expect(rig.scheduler.pending, isEmpty);
        });
      }

      test('a movie with no scares', () async {
        final rig = OneWarnerRig(movie: movieWithScaresAt('Quiet', const []))
          ..playTo(seconds(30));

        await rig.leave();

        expect(rig.scheduler.pending, isEmpty);
      });
    },
  );

  group('#419 AC-6: stopping while away leaves none pending', () {
    final stops = <String, void Function(OneWarnerRig)>{
      'pausing': (rig) => rig.playback.pause(),
      'finishing': (rig) => rig.tickAt(_runtime),
      'ending the movie': (rig) => rig.selection.value = null,
    };
    for (final MapEntry(key: name, value: stop) in stops.entries) {
      test(name, () async {
        final rig = OneWarnerRig(
          movie: movieWithScaresAt('Movie', [
            scareA,
            scareB,
          ], runtime: _runtime),
        )..playTo(seconds(30));
        await rig.leave();
        expect(rig.pending, [scareA, scareB]);

        stop(rig);

        expect(rig.scheduler.pending, isEmpty);
      });
    }
  });

  test('#419 AC-21: a scare too close to schedule warns in the app', () async {
    final rig = OneWarnerRig()
      ..playTo(warningA - const Duration(milliseconds: 500));
    rig.scheduler.accept = (times) => times.skip(1);
    await rig.leave();
    expect(rig.pending, [scareB]);

    rig.tickThrough([warningA, scareA, warningB, scareB]);

    expect(rig.alerted, [scareA]);
  });

  test('#419 AC-22: the app warns about the scares past the 63 that '
      'notifications can hold', () async {
    final times = [for (var i = 1; i <= 65; i++) seconds(i * 20)];
    final rig = OneWarnerRig(movie: movieWithScaresAt('Busy', times))
      ..playTo(Duration.zero);
    await rig.leave();
    expect(rig.pending, times.take(63));

    rig.tickThrough([for (final time in times) time - rig.lead]);

    expect(rig.alerted, times.skip(63));
  });

  test('#419 AC-23: scares due from the start stay with the app', () async {
    final movie = movieWithScaresAt('Early', [
      Duration.zero,
      seconds(5),
      scareA,
    ]);
    final foreground = OneWarnerRig(movie: movie)..playTo(oneMillisecond);
    final rig = OneWarnerRig(movie: movie)..playback.start();

    await rig.leave();
    expect(rig.pending, [scareA]);
    rig.tickAt(oneMillisecond);

    expect(rig.alerted, foreground.alerted);
    expect(rig.alerted, [seconds(5)]);
  });
}
