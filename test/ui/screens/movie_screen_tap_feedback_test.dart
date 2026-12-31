import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../components/skip_button_finders.dart';
import '../watch_movie.dart';

/// The movie "ends" at its last scare, 2:00.
final _movie = movieWithScaresAt('Two Scares', [seconds(60), seconds(120)]);

Future<AppHarness> _watch(WidgetTester tester) async {
  final app = AppHarness([_movie]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  await watchMovie(tester);
  app.tapFeedback.reset();
  return app;
}

Future<void> _tickAt(WidgetTester tester, AppHarness app, int second) async {
  app.clock.tickAt(seconds(second));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump();
}

final _control = find.byType(PlaybackControl);

void main() {
  testWidgets('AC-5: play/pause confirms each tap once', (tester) async {
    final app = await _watch(tester);

    await _tap(tester, _control);
    expect(app.tapFeedback.tapCount, 1);
    expect(app.clock.isRunning, isFalse);

    await _tap(tester, _control);
    expect(app.tapFeedback.tapCount, 2);
    expect(app.clock.isRunning, isTrue);
  });

  testWidgets('AC-6: each arrow confirms once and moves by 5 s', (
    tester,
  ) async {
    final app = await _watch(tester);
    await _tickAt(tester, app, 60);

    for (final (index, (arrow, second)) in [
      (skipBack, 55),
      (skipForward, 60),
    ].indexed) {
      await _tap(tester, arrow);

      expect(app.tapFeedback.tapCount, index + 1);
      expect(app.clock.elapsed, seconds(second));
    }
  });

  testWidgets('AC-7: a disabled arrow gives no haptic', (tester) async {
    final app = await _watch(tester);

    await _tap(tester, skipBack);

    expect(app.tapFeedback.tapCount, 0);
    expect(app.clock.elapsed, Duration.zero);
  });

  testWidgets('EC-2: five quick play/pause taps confirm five times', (
    tester,
  ) async {
    final app = await _watch(tester);

    for (var tap = 0; tap < 5; tap++) {
      await _tap(tester, _control);
    }

    expect(tester.takeException(), isNull);
    expect(app.tapFeedback.tapCount, 5);
    expect(app.clock.isRunning, isFalse);
    expect(find.byTooltip(PlaybackControl.playLabel), findsOneWidget);
  });

  group('EC-3: a tap at a boundary adds a haptic, never an alert', () {
    for (final (name, second) in [('0:00', 0), ('a scare', 60)]) {
      testWidgets('EC-3: paused at $name', (tester) async {
        final app = await _watch(tester);
        await _tickAt(tester, app, second);
        await _tap(tester, _control);
        final alerts = app.alert.warned.length;

        await _tap(tester, _control);
        await _tap(tester, skipForward);

        expect(app.tapFeedback.tapCount, 3);
        expect(app.alert.warned, hasLength(alerts));
      });
    }

    testWidgets('EC-3: at the last scare', (tester) async {
      final app = await _watch(tester);
      await _tickAt(tester, app, 60);
      await _tickAt(tester, app, 120);
      expect(app.alert.warned, hasLength(2));

      await _tap(tester, skipBack);

      expect(app.tapFeedback.tapCount, 1);
      expect(app.alert.warned, hasLength(2));
    });
  });

  testWidgets('EC-4: reaching a scare alerts without a tap haptic', (
    tester,
  ) async {
    final app = await _watch(tester);

    await _tickAt(tester, app, 60);

    expect(app.alert.warned, hasLength(1));
    expect(app.tapFeedback.tapCount, 0);
  });
}
