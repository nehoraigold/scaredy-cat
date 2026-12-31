import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../record_platform_messages.dart';
import 'skip_arrows_harness.dart';

void main() {
  testWidgets('#505 AC-1: while playing, forward and back move exactly 5 s, '
      'shown on the next frame', (tester) async {
    const start = Duration(minutes: 1, seconds: 30, milliseconds: 400);
    final app = await startSkippingAt(tester, start);

    for (final (arrow, elapsed, line, countdown) in [
      (skipForward, start + seconds(5), '0:01:35', '00:25'),
      (skipBack, start, '0:01:30', '00:30'),
    ]) {
      await tester.tap(arrow);
      await tester.pump();

      expect(app.clock.elapsed, elapsed);
      expect(app.clock.isRunning, isTrue);
      expect(elapsedLine(line), findsOneWidget);
      expect(find.text(countdown), findsOneWidget);
    }
  });

  testWidgets('#505 AC-2: while paused, the time moves and stays paused', (
    tester,
  ) async {
    final app = await startSkippingAt(tester, seconds(90), isPaused: true);

    for (final (arrow, line) in [
      (skipBack, '0:01:25'),
      (skipForward, '0:01:30'),
    ]) {
      await tester.tap(arrow);
      await tester.pump();

      expect(elapsedLine(line), findsOneWidget);
      expect(app.clock.isRunning, isFalse);
      expect(find.byTooltip(PlaybackControl.playLabel), findsOneWidget);
    }
  });

  for (final direction in [-1, 1]) {
    testWidgets(
      '#505 AC-3: from 1 to 14 s ${direction < 0 ? 'ahead' : 'behind'}'
      ', the nearest whole number of taps gets within 2 s',
      (tester) async {
        final app = await startSkippingAt(tester, seconds(90));

        for (var off = 1; off <= 14; off++) {
          app.clock.seekTo(seconds(90));
          final target = seconds(90 + direction * off);

          await skipBy(tester, direction * (off / 5).round() * 5);

          final left = (target - app.clock.elapsed).abs();
          expect(left, lessThanOrEqualTo(seconds(2)), reason: '$off s off');
        }
      },
    );
  }

  testWidgets('#505 AC-4: ten quick taps each move, confirm and announce', (
    tester,
  ) async {
    final app = await startSkippingAt(tester, seconds(5));
    final announced = recordAnnouncements(tester);

    await skipBy(tester, 50);

    expect(app.clock.elapsed, seconds(55));
    expect(elapsedLine('0:00:55'), findsOneWidget);
    expect(app.tapFeedback.tapCount, 10);
    expect(announced, hasLength(10));
    expect(announced.last, 'Moved to 0:00:55');
  });

  testWidgets('#505 AC-4: a play/pause tap between two arrow taps loses '
      'neither', (tester) async {
    final app = await startSkippingAt(tester, seconds(5));

    for (final control in [
      skipForward,
      find.byType(PlaybackControl),
      skipForward,
    ]) {
      await tester.tap(control);
      await tester.pump();
    }

    expect(app.clock.elapsed, seconds(15));
    expect(app.clock.isRunning, isFalse);
    expect(app.tapFeedback.tapCount, 3);
    await tester.pumpAndSettle();
  });
}
