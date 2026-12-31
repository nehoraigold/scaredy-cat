import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import '../ui/timer_harness.dart';
import 'restoring_app.dart';
import 'saved_session_app.dart';

const Buzz _firstOnTime = (firstScare, Duration(minutes: 1, seconds: 57));
const Buzz _secondOnTime = (secondScare, Duration(minutes: 4, seconds: 57));

/// Launches [away] after both warnings were left to notifications at 1:00,
/// [undelivered] of which never fired, and plays past the last scare.
Future<List<Buzz>> _buzzesAfter(
  WidgetTester tester, {
  required Duration away,
  required int? undelivered,
}) async {
  final app = RestoringApp();
  await app.save(byNotification: {firstScare, secondScare});
  app.scheduler.undelivered = () => undelivered;
  await app.launch(tester, away: away);
  expect(app.scheduler.takeBackCount, 1);
  await app.playTo(tester, secondScare + seconds(1));
  return app.buzzes;
}

void main() {
  testWidgets('#402 AC-9: a scare ahead whose notification came does not buzz '
      'again', (tester) async {
    expect(await _buzzesAfter(tester, away: seconds(58), undelivered: 1), [
      _secondOnTime,
    ]);
  });

  for (final (name, undelivered) in [
    ('AC-10: a dropped', 2),
    ('AC-11: an unknown', null),
  ]) {
    testWidgets('#402 $name notification makes the app buzz on reopening, '
        'once', (tester) async {
      expect(
        await _buzzesAfter(tester, away: seconds(58), undelivered: undelivered),
        [(firstScare, seconds(118)), _secondOnTime],
      );
    });
  }

  for (final (name, undelivered) in [
    ('AC-12: before any warning is due', 2),
    ('AC-17: killed between the take-back and the save', 0),
  ]) {
    testWidgets('#402 $name, every scare buzzes once on time', (tester) async {
      expect(
        await _buzzesAfter(tester, away: seconds(30), undelivered: undelivered),
        [_firstOnTime, _secondOnTime],
      );
    });
  }

  for (final undelivered in [2, 1, null]) {
    testWidgets('#402 AC-13: a scare that passed while closed never buzzes '
        '(undelivered: $undelivered)', (tester) async {
      expect(
        await _buzzesAfter(
          tester,
          away: const Duration(minutes: 2),
          undelivered: undelivered,
        ),
        [_secondOnTime],
      );
    });
  }

  testWidgets('#402 AC-14: a scare exactly at the restored position does not '
      'buzz', (tester) async {
    expect(await _buzzesAfter(tester, away: seconds(60), undelivered: null), [
      _secondOnTime,
    ]);
  });

  for (final (away, onReopening) in [
    (56, <Buzz>[]),
    (57, [_firstOnTime]),
    (58, [(firstScare, seconds(118))]),
  ]) {
    testWidgets('#402 AC-15: killed while on screen, reopened $away s later, '
        'each scare buzzes once', (tester) async {
      final app = RestoringApp();
      await app.save();

      await app.launch(tester, away: seconds(away));
      expect(app.buzzes, onReopening);

      await app.playTo(tester, secondScare);
      expect(app.buzzes, [
        if (onReopening.isEmpty) _firstOnTime else ...onReopening,
        _secondOnTime,
      ]);
    });
  }

  testWidgets('#402 AC-16: a scare the app already buzzed for does not buzz '
      'again', (tester) async {
    final app = RestoringApp();
    await app.save(position: seconds(118));

    await app.launch(tester);
    await app.playTo(tester, secondScare);

    expect(app.buzzes, [_secondOnTime]);
  });

  testWidgets('#402 AC-18: a paused session keeps what notifications already '
      'warned about', (tester) async {
    final app = RestoringApp();
    await app.save(
      position: seconds(118),
      isPlaying: false,
      warnedThrough: seconds(63),
      byNotification: {firstScare},
    );

    await app.launch(tester);
    await tapPlaybackControl(tester);
    await app.playTo(tester, secondScare);

    expect(app.buzzes, [_secondOnTime]);
  });
}
