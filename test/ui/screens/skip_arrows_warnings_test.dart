import 'package:flutter_test/flutter_test.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../timer_harness.dart';
import 'skip_arrows_harness.dart';

final _scare = seconds(60);

// Every movie here has a scare at 1:00, which warns at 0:57.
void main() {
  for (final (start, landing) in [(56, 61), (55, 60)]) {
    testWidgets('#505 AC-12: from $start s forward over the scare to $landing '
        's never warns', (tester) async {
      final app = await startSkippingAt(tester, seconds(start));

      await tester.tap(skipForward);
      await tester.pump();
      expect(app.clock.elapsed, seconds(landing));
      expect(warnings(app), isEmpty);

      app.clock.emitTick();
      await playOn(tester, app, 70);
      expect(warnings(app), isEmpty);
    });
  }

  for (final isPaused in [false, true]) {
    testWidgets('#505 AC-13: paused $isPaused, forward into the lead warns at '
        'once, and only once', (tester) async {
      final app = await startSkippingAt(
        tester,
        seconds(53),
        isPaused: isPaused,
      );

      await tester.tap(skipForward);
      expect(warnings(app), [_scare]);

      if (isPaused) await tapPlaybackControl(tester);
      await playOn(tester, app, 60);
      expect(warnings(app), [_scare]);
    });
  }

  testWidgets('#505 AC-14: a scare moved back ahead warns once more', (
    tester,
  ) async {
    final app = await startSkippingAt(tester, seconds(56));
    await playOn(tester, app, 61);
    expect(warnings(app), [_scare]);

    await tester.tap(skipBack);
    await tester.pump();
    expect(app.clock.elapsed, seconds(56));
    expect(warnings(app), [_scare]);

    await playOn(tester, app, 57);
    expect(warnings(app), [_scare, _scare]);
    await playOn(tester, app, 60);
    expect(warnings(app), [_scare, _scare]);
  });

  testWidgets('#505 AC-15: forward past a scare that already warned adds no '
      'warning', (tester) async {
    final app = await startSkippingAt(tester, seconds(56));
    await playOn(tester, app, 57);
    expect(warnings(app), [_scare]);

    await tester.tap(skipForward);
    await tester.pump();
    expect(app.clock.elapsed, seconds(62));
    await playOn(tester, app, 70);

    expect(warnings(app), [_scare]);
  });

  group('#505 AC-16: paused exactly on a scare that warned,', () {
    testWidgets('#505 AC-16: forward never warns again', (tester) async {
      final app = await startSkippingAt(tester, seconds(56));
      await playOn(tester, app, 60);
      await tapPlaybackControl(tester);

      await tester.tap(skipForward);
      await tapPlaybackControl(tester);
      await playOn(tester, app, 75);

      expect(warnings(app), [_scare]);
    });

    testWidgets('#505 AC-16: back warns once more at 0:57', (tester) async {
      final app = await startSkippingAt(tester, seconds(56));
      await playOn(tester, app, 60);
      await tapPlaybackControl(tester);

      await tester.tap(skipBack);
      await tapPlaybackControl(tester);
      await playOn(tester, app, 56);
      expect(warnings(app), [_scare]);

      await playOn(tester, app, 57);
      expect(warnings(app), [_scare, _scare]);
      await playOn(tester, app, 60);
      expect(warnings(app), [_scare, _scare]);
    });
  });
}
