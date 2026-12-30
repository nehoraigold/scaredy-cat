import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import 'one_warner_rig.dart';

void main() {
  test('#419 AC-7: the app stays quiet for scares whose notifications fired '
      'while away', () async {
    final rig = await OneWarnerRig.leftAt(seconds(30));

    rig
      ..tickThrough([warningA, scareA, warningB])
      ..appUse.comeBack()
      ..tickAt(warningB + seconds(1));

    expect(rig.alerted, isEmpty);
  });

  group('#419 AC-8: a scare notified during suspension is not repeated', () {
    test('when the tick comes after the return', () async {
      final rig = await OneWarnerRig.leftAt(seconds(82));

      rig
        ..suspendUntil(seconds(95))
        ..appUse.comeBack()
        ..clock.emitTick();

      expect(rig.alerted, isEmpty);
      rig.tickThrough([scareA, warningB, scareB]);
      expect(rig.alerted, [scareB]);
    });

    test('when the tick comes before the return', () async {
      final rig = await OneWarnerRig.leftAt(seconds(82));

      rig
        ..tickAt(seconds(95))
        ..appUse.comeBack();

      expect(rig.alerted, isEmpty);
      rig.tickThrough([scareA, warningB, scareB]);
      expect(rig.alerted, [scareB]);
    });
  });

  test('#419 AC-9: a scare that has not fired is taken back', () async {
    final rig = await OneWarnerRig.leftAt(seconds(60));

    rig
      ..tickAt(seconds(70))
      ..appUse.comeBack();
    expect(rig.scheduler.pending, isEmpty);

    rig.tickAt(warningA);
    expect(rig.alerted, [scareA]);
    rig.tickAt(scareA);
    expect(rig.alerted, [scareA]);
  });

  test('#419 AC-10: leaving again never repeats a fired scare', () async {
    final rig = await OneWarnerRig.leftAt(seconds(82));
    rig
      ..suspendUntil(seconds(92))
      ..appUse.comeBack();

    await rig.leave();

    expect(rig.pending, [scareB]);
    rig.tickThrough([seconds(95), scareA]);
    expect(rig.alerted, isEmpty);
  });

  test('#419 AC-11: quick leaving and returning still warns once', () async {
    final rig = OneWarnerRig()..playTo(seconds(30));
    for (var cycle = 1; cycle <= 10; cycle++) {
      // Half return before the scheduler answers, half after.
      cycle.isOdd ? rig.appUse.leave() : await rig.leave();
      rig
        ..tickAt(seconds(30 + cycle))
        ..appUse.comeBack();
    }
    await pumpEventQueue();
    expect(rig.scheduler.pending, isEmpty);

    rig.tickThrough([warningA - oneMillisecond]);
    expect(rig.alerted, isEmpty);
    rig.tickThrough([warningA, scareA]);
    expect(rig.alerted, [scareA]);
    rig.tickThrough([warningB, scareB]);
    expect(rig.alerted, [scareA, scareB]);
  });

  for (final (name, appOwned, left) in [
    ('first', seconds(100), seconds(101)),
    ('last', seconds(101), seconds(100)),
  ]) {
    test('#419 AC-12: of two due at once, the app warns about its own when '
        'it comes $name', () async {
      final rig = OneWarnerRig(
        movie: movieWithScaresAt('Pair', [appOwned, left]),
      )..playTo(seconds(60));
      final ownDue = rig.dueTime(appOwned);
      rig.scheduler.accept = (times) => times.where((time) => time != ownDue);
      await rig.leave();
      expect(rig.pending, [left]);

      rig.tickAt(seconds(91));

      expect(rig.alerted, [appOwned]);
    });
  }

  group('#419 AC-13: moving the timer after a scare fired', () {
    test('back to before its warning warns again', () async {
      final rig = await OneWarnerRig.leftAt(seconds(82));
      rig
        ..tickAt(seconds(95))
        ..appUse.comeBack()
        ..playback.adjustBy(seconds(-15));
      expect(rig.alerted, isEmpty);

      rig.tickAt(warningA);

      expect(rig.alerted, [scareA]);
    });

    test('back before any tick saw it fire warns again', () async {
      final rig = await OneWarnerRig.leftAt(seconds(82));
      rig
        ..suspendUntil(seconds(95))
        ..appUse.comeBack()
        ..playback.adjustBy(seconds(-12));
      expect(rig.alerted, isEmpty);

      rig.tickAt(warningA);

      expect(rig.alerted, [scareA]);
    });

    test('past a scare never warns about it', () async {
      final rig = await OneWarnerRig.leftAt(seconds(60));
      rig
        ..appUse.comeBack()
        ..playback.adjustBy(seconds(60))
        ..tickAt(seconds(121));

      expect(rig.alerted, isEmpty);
    });
  });

  group('#419 AC-31: at the exact warning moment', () {
    final stops = <String, void Function(OneWarnerRig)>{
      'returning': (rig) => rig.appUse.comeBack(),
      'pausing': (rig) => rig
        ..playback.pause()
        ..appUse.comeBack()
        ..playback.start(),
    };
    for (final MapEntry(key: name, value: stop) in stops.entries) {
      test('$name on it leaves the scare to its notification', () async {
        final rig = await OneWarnerRig.leftAt(seconds(60));

        rig.suspendUntil(warningA);
        stop(rig);
        rig
          ..clock.emitTick()
          ..tickAt(scareA);

        expect(rig.alerted, isEmpty);
      });

      test('$name 1 ms before it gives the scare back to the app', () async {
        final rig = await OneWarnerRig.leftAt(seconds(60));

        rig.suspendUntil(warningA - oneMillisecond);
        stop(rig);
        rig.clock.emitTick();
        expect(rig.alerted, isEmpty);
        rig.tickThrough([warningA, scareA]);

        expect(rig.alerted, [scareA]);
      });
    }
  });

  test('#419 AC-32: a last scare at the end of the movie, left to a '
      'notification, stays quiet as the movie finishes', () async {
    final rig = OneWarnerRig(
      movie: movieWithScaresAt('End', [scareA], runtime: scareA),
      lead: Duration.zero,
    )..playTo(seconds(30));
    await rig.leave();
    expect(rig.pending, [scareA]);

    rig.tickAt(scareA);

    expect(rig.playback.isPlaying, isFalse);
    expect(rig.alerted, isEmpty);
    expect(rig.scheduler.pending, isEmpty);
  });
}
