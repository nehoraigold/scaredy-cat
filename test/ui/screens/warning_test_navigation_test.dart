import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_actions.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_countdown.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_start.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';

import '../find_back_button.dart';
import 'warning_test_harness.dart';

typedef _Labels = WarningTestActions;

void main() {
  testWidgets('AC-31: Back pops the test from Start', (tester) async {
    await pumpWarningTest(tester);

    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();

    expect(testScreen, findsNothing);
    expect(find.text(WarningsArea.title), findsOneWidget);
  });

  testWidgets('AC-31: Back pops the test from the question', (tester) async {
    final app = await pumpWarningTest(tester);
    await reachQuestion(tester, app);

    await app.systemBack(tester);

    expect(testScreen, findsNothing);
  });

  testWidgets('AC-31 and AC-33: Back while waiting cancels the pending test '
      'and leaves no error or timer behind', (tester) async {
    final app = await pumpWarningTest(tester);
    await sendTest(tester);

    await app.systemBack(tester);

    expect(testScreen, findsNothing);
    expect(app.warningTestSender.pending, isNull);
    expect(app.warningTestSender.cancels, 1);
    expect(app.visibility.isDisposed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-32: a second visit starts at Start with a fresh test', (
    tester,
  ) async {
    final app = await pumpWarningTest(tester);
    await reachQuestion(tester, app);
    await app.systemBack(tester);
    final visibilities = app.createdVisibilities.length;

    await openWarningTest(tester);

    expect(find.text(WarningTestStart.intro), findsOneWidget);
    expect(actionLabels(tester), [_Labels.sendLabel]);
    expect(app.createdVisibilities, hasLength(visibilities + 1));
  });

  testWidgets('AC-34: a double tap on Done pops one route', (tester) async {
    final app = await pumpWarningTest(tester);
    await reachQuestion(tester, app);
    await tapAction(tester, _Labels.yesLabel);

    final done = find.text(_Labels.doneLabel);
    await tester.tap(done);
    await tester.tap(done, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(testScreen, findsNothing);
    expect(find.text(WarningsArea.title), findsOneWidget);
  });

  testWidgets('AC-34: a double tap on Send sends once', (tester) async {
    final app = await pumpWarningTest(tester);

    final send = find.text(_Labels.sendLabel);
    await tester.tap(send);
    await tester.tap(send, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(app.warningTestSender.sends, hasLength(1));
    expect(find.text(WarningTestCountdown.lockNow), findsOneWidget);
    await app.unmount(tester);
  });
}
