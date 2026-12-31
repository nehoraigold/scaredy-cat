import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/jump_scares/jump_scare_type.dart';

import '../../fakes/long_movies.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../record_platform_messages.dart';
import '../timer_harness.dart';
import 'ring_steps_harness.dart';

List<Duration> _warnedTimes(AppHarness app) => [
  for (final scare in app.alert.warned) scare.time,
];

void main() {
  for (final isPaused in [false, true]) {
    final state = isPaused ? 'paused' : 'playing';
    testWidgets('AC-1: $state, the ring reads its value and what each step '
        'would read', (tester) async {
      await startAt(tester, minutes(27), isPaused: isPaused);

      expectSteps(
        tester,
        value: '27%, 2 jump scares ahead',
        increased: '32%, 1 jump scare ahead',
        decreased: '22%, 2 jump scares ahead',
      );
    });

    testWidgets('AC-2, #505 AC-23: $state, each step moves 5 minutes, '
        'announces the time once, and gives no haptic', (tester) async {
      final app = await startAt(tester, minutes(27), isPaused: isPaused);
      final announced = recordAnnouncements(tester);

      for (final (step, minute) in [
        (increase, 32),
        (decrease, 27),
        (decrease, 22),
      ]) {
        await step(tester);
        expect(app.clock.elapsed, minutes(minute));
      }

      expect(announced, [
        'Moved to 0:32:00',
        'Moved to 0:27:00',
        'Moved to 0:22:00',
      ]);
      expect(app.clock.isRunning, !isPaused);
      expect(app.tapFeedback.tapCount, 0);
    });
  }

  testWidgets('AC-3: with spoiler-free on, nothing it reads or announces is '
      'about scares', (tester) async {
    final app = await startAt(tester, minutes(27), spoilerFree: true);
    final announced = recordAnnouncements(tester);
    expectSteps(tester, value: '27%', increased: '32%', decreased: '22%');

    await increase(tester);

    expect(app.clock.elapsed, minutes(32));
    expect(announced, ['Moved to 0:32:00']);
  });

  testWidgets('AC-3: under Major only, all three values count major scares', (
    tester,
  ) async {
    final movie = movieWithTypedScares({
      minutes(30).inSeconds: JumpScareType.major,
      minutes(31).inSeconds: JumpScareType.minor,
      minutes(50).inSeconds: JumpScareType.major,
    }, runtime: minutes(100));
    await startAt(tester, minutes(27), movie: movie, majorOnly: true);

    expectSteps(
      tester,
      value: '27%, 2 major jump scares ahead',
      increased: '32%, 1 major jump scare ahead',
      decreased: '22%, 2 major jump scares ahead',
    );
  });

  group('AC-4: warnings follow the skip arrows', () {
    testWidgets('a step into the lead alerts at once, and once', (
      tester,
    ) async {
      final app = await startAt(tester, minutes(4, 58));

      await increase(tester);
      expect(_warnedTimes(app), [minutes(10)]);

      await tickTo(tester, app, minutes(10));
      expect(_warnedTimes(app), [minutes(10)]);
    });

    for (final start in [minutes(5), minutes(7)]) {
      testWidgets('a step from $start onto or past a scare alerts nothing', (
        tester,
      ) async {
        final app = await startAt(tester, start);

        await increase(tester);
        app.clock.emitTick();

        expect(_warnedTimes(app), isEmpty);
      });
    }

    testWidgets('a step back before a warned scare lets it alert again', (
      tester,
    ) async {
      final app = await startAt(tester, minutes(9, 57));
      await tickTo(tester, app, minutes(12));

      await decrease(tester);
      expect(_warnedTimes(app), [minutes(10)]);

      await tickTo(tester, app, minutes(9, 57));
      await tickTo(tester, app, minutes(10));
      expect(_warnedTimes(app), [minutes(10), minutes(10)]);
    });

    testWidgets('a step back to within the lead of a warned scare does not '
        'alert again', (tester) async {
      final app = await startAt(tester, minutes(9, 57));
      await tickTo(tester, app, minutes(14, 58));

      await decrease(tester);
      await tickTo(tester, app, minutes(10));

      expect(_warnedTimes(app), [minutes(10)]);
    });
  });
}
