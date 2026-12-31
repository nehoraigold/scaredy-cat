import 'package:flutter_test/flutter_test.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../timer_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';

final _scare = seconds(60);

// Every movie here has a scare at 1:00, which warns at 0:57.
void main() {
  testWidgets('#403 AC-8: forward 30 over the scare never warns', (
    tester,
  ) async {
    final app = await startWithSteps(tester, seconds(40), forward: 30);

    await tester.tap(skipForward);
    await tester.pump();
    expect(app.clock.elapsed, seconds(70));
    await playOn(tester, app, 80);

    expect(warnings(app), isEmpty);
  });

  testWidgets('#403 AC-8: forward 30 onto the warning point warns once', (
    tester,
  ) async {
    final app = await startWithSteps(tester, seconds(27), forward: 30);

    await tester.tap(skipForward);
    await tester.pump();
    expect(app.clock.elapsed, seconds(57));
    expect(warnings(app), [_scare]);

    await playOn(tester, app, 70);
    expect(warnings(app), [_scare]);
  });

  testWidgets('#403 AC-8: a scare that back 15 moves ahead again warns once '
      'more', (tester) async {
    final app = await startWithSteps(tester, seconds(56), back: 15);
    await playOn(tester, app, 65);
    expect(warnings(app), [_scare]);

    await tester.tap(skipBack);
    await tester.pump();
    expect(app.clock.elapsed, seconds(50));
    await playOn(tester, app, 65);

    expect(warnings(app), [_scare, _scare]);
  });

  testWidgets('#403 AC-9: back 15 while paused exactly on a scare warns only '
      'after resuming, at 0:57', (tester) async {
    final app = await startWithSteps(tester, seconds(56), back: 15);
    await playOn(tester, app, 60);
    await tapPlaybackControl(tester);

    await tester.tap(skipBack);
    await tester.pumpAndSettle();
    expect(app.clock.elapsed, seconds(45));
    expect(warnings(app), [_scare]);

    await tapPlaybackControl(tester);
    await playOn(tester, app, 56);
    expect(warnings(app), [_scare]);
    await playOn(tester, app, 57);
    expect(warnings(app), [_scare, _scare]);
    await playOn(tester, app, 65);
    expect(warnings(app), [_scare, _scare]);
  });

  testWidgets('#403 AC-25: with a picker open the timer runs on and warns', (
    tester,
  ) async {
    final app = await startSkippingAt(tester, seconds(50));
    await holdArrow(tester, skipBack);

    await playOn(tester, app, 57);

    expect(warnings(app), [_scare]);
    expect(elapsedLine('0:00:57'), findsOneWidget);
    expect(find.text('00:03'), findsOneWidget);
    expect(stepPicker, findsOneWidget);
  });

  testWidgets('#403 AC-25: with no runtime, the last scare turns forward off '
      'under its open picker, which still works', (tester) async {
    final app = await startSkippingAt(tester, seconds(115), movie: noRuntime);
    await holdArrow(tester, skipForward);

    await playOn(tester, app, 120);
    expect(isSkipEnabled(tester, skipForward), isFalse);
    expect(stepPicker, findsOneWidget);

    await tester.tap(stepOption(15));
    await tester.pumpAndSettle();
    expect(skipNumbers(tester), ['5', '15']);
  });
}
