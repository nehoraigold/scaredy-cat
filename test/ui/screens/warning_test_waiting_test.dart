import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring_painter.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_actions.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_content.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_countdown.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_messages.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_start.dart';

import 'warning_test_harness.dart';

double _ringProgress(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((paint) => paint.painter)
    .whereType<TimerRingPainter>()
    .single
    .progress;

void main() {
  testWidgets('AC-13: Waiting shows the ring, the seconds, what to do and '
      'Cancel; each second moves the digit and the ring', (tester) async {
    final app = await pumpWarningTest(tester);
    await sendTest(tester);

    expect(find.text('10'), findsOneWidget);
    expect(_ringProgress(tester), 0);
    expect(find.text(WarningTestCountdown.lockNow), findsOneWidget);
    expect(find.text(WarningTestCountdown.arrivesSoon), findsOneWidget);
    expect(find.text(WarningTestCountdown.keepLocked), findsOneWidget);
    expect(
      find.widgetWithText(
        SecondaryActionButton,
        WarningTestActions.cancelLabel,
      ),
      findsOneWidget,
    );
    for (final seconds in [9, 8, 7]) {
      await waitSeconds(tester, app, 1);
      expect(find.text('$seconds'), findsOneWidget);
      expect(_ringProgress(tester), closeTo(1 - seconds / 10, 1e-9));
    }
    await app.unmount(tester);
  });

  testWidgets('AC-14: Cancel test cancels the pending test and returns to '
      'Start', (tester) async {
    final app = await pumpWarningTest(tester);
    await sendTest(tester);

    await tapAction(tester, WarningTestActions.cancelLabel);

    expect(app.warningTestSender.cancels, 1);
    expect(app.warningTestSender.pending, isNull);
    expect(find.text(WarningTestStart.intro), findsOneWidget);
  });

  testWidgets('AC-15: back after the delay, the confused cat asks', (
    tester,
  ) async {
    final app = await pumpWarningTest(tester);

    await reachQuestion(tester, app);

    final cat = tester.widget<ScaredyCatLogo>(find.byType(ScaredyCatLogo));
    expect(cat.expression, LogoExpression.confused);
    expect(find.text(WarningTestContent.questionTitle), findsOneWidget);
    expect(find.text(WarningTestContent.questionDetail), findsOneWidget);
  });

  testWidgets('AC-16: if the app never leaves, it says the app was open and '
      'offers Try again', (tester) async {
    final app = await pumpWarningTest(tester);
    await sendTest(tester);

    await waitSeconds(tester, app, 9);
    await tester.pumpAndSettle();

    expect(find.text(WarningTestMessages.appWasOpen.text), findsOneWidget);
    expect(actionLabels(tester), [WarningTestActions.tryAgainLabel]);
    expect(app.warningTestSender.pending, isNull);
  });

  testWidgets('AC-17: back before the delay, it says so, offers Try again and '
      'cancels the test', (tester) async {
    final app = await pumpWarningTest(tester);
    await sendTest(tester);

    app.visibility.hide();
    app.wallClock.advance(const Duration(seconds: 4));
    app.visibility.show();
    await tester.pumpAndSettle();

    expect(find.text(WarningTestMessages.cameBackEarly.text), findsOneWidget);
    expect(actionLabels(tester), [WarningTestActions.tryAgainLabel]);
    expect(app.warningTestSender.cancels, 1);
  });

  testWidgets('AC-18: a failed send says so, and Try again sends again', (
    tester,
  ) async {
    final app = await pumpWarningTest(tester);
    app.warningTestSender.failSends = true;
    await sendTest(tester);

    expect(find.text(WarningTestMessages.sendFailed.text), findsOneWidget);
    await tapAction(tester, WarningTestActions.tryAgainLabel);

    expect(app.warningTestSender.sends, hasLength(2));
  });
}
