import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import 'one_warner_rig.dart';

/// A rig playing at 0:30 whose scheduler answers only when told to, left.
OneWarnerRig _leftWithAnswerHeld() {
  final rig = OneWarnerRig()..playTo(seconds(30));
  rig.scheduler.holdsAnswers = true;
  rig.appUse.leave();
  return rig;
}

Future<void> _answer(OneWarnerRig rig, int index, List<DateTime> times) {
  rig.scheduler.answer(index, times);
  return pumpEventQueue();
}

void _tickThroughBoth(OneWarnerRig rig) =>
    rig.tickThrough([warningA, scareA, warningB, scareB]);

void main() {
  test('#419 AC-18: with access revoked before the second leave, the app '
      'warns about both', () async {
    final rig = await OneWarnerRig.leftAt(seconds(30));
    rig.appUse.comeBack();
    rig.scheduler.accept = (_) => const [];

    await rig.leave();
    _tickThroughBoth(rig);

    expect(rig.alerted, [scareA, scareB]);
  });

  test('#419 AC-19: until the answer comes the app warns, and the answer '
      'repeats nothing', () async {
    final rig = _leftWithAnswerHeld();
    final times = rig.scheduler.pending;

    rig.tickAt(warningA);
    expect(rig.alerted, [scareA]);

    await _answer(rig, 0, times);
    rig.tickThrough([scareA, warningB, scareB]);

    expect(rig.alerted, [scareA]);
  });

  group('#419 AC-24: an answer after warnings stopped is ignored', () {
    test('when the viewer returned', () async {
      final rig = _leftWithAnswerHeld();
      final times = rig.scheduler.pending;
      rig.appUse.comeBack();

      await _answer(rig, 0, times);
      _tickThroughBoth(rig);

      expect(rig.alerted, [scareA, scareB]);
    });

    test('when playback paused', () async {
      final rig = _leftWithAnswerHeld();
      final times = rig.scheduler.pending;
      rig.playback.pause();

      await _answer(rig, 0, times);
      rig
        ..appUse.comeBack()
        ..playback.start();
      _tickThroughBoth(rig);

      expect(rig.alerted, [scareA, scareB]);
    });
  });

  test('#419 AC-25: only the latest schedule can be answered', () async {
    final rig = _leftWithAnswerHeld();
    final times = rig.scheduler.pending;
    rig.appUse
      ..comeBack()
      ..leave();

    await _answer(rig, 0, times);
    await _answer(rig, 1, const []);
    _tickThroughBoth(rig);

    expect(rig.alerted, [scareA, scareB]);
  });

  group('#419 AC-26: a late answer after the session is gone', () {
    test('BackgroundWarnings disposed', () async {
      final rig = _leftWithAnswerHeld();
      final times = rig.scheduler.pending;
      rig.warnings.dispose();

      await _answer(rig, 0, times);
      rig.tickAt(warningA);

      expect(rig.alerted, [scareA]);
    });

    test('the movie ended', () async {
      final rig = _leftWithAnswerHeld();
      final times = rig.scheduler.pending;
      rig.selection.value = null;

      await _answer(rig, 0, times);

      expect(rig.playback.warned.byNotification, isEmpty);
    });

    test('another movie with a scare at the same time', () async {
      final rig = _leftWithAnswerHeld();
      final times = rig.scheduler.pending;
      rig.selection.value = movieWithScaresAt('Other', [scareA]);
      rig.appUse.comeBack();

      await _answer(rig, 0, times);
      rig.playTo(warningA);

      expect(rig.alerted, [scareA]);
    });
  });
}
