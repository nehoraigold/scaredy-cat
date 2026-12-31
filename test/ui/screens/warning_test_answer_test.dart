import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/warnings/warning_test_result_preference.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/things_to_check.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_actions.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_content.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_countdown.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_messages.dart';

import '../app_harness.dart';
import 'warning_test_harness.dart';

typedef _Labels = WarningTestActions;

const _iPhoneAnswers = [
  (_Labels.yesOnPhoneLabel, WarningTestResult.feltOnPhone),
  (_Labels.yesOnWatchLabel, WarningTestResult.feltOnWatch),
  (_Labels.noLabel, WarningTestResult.notFelt),
];

Future<AppHarness> _asking(
  WidgetTester tester, [
  WarningDestination destination = WarningDestination.phoneOrWatch,
]) async {
  final app = await pumpWarningTest(tester, destination: destination);
  await reachQuestion(tester, app);
  return app;
}

WarningTestResult _saved(WidgetTester tester) =>
    tester.element(testScreen).read<WarningTestResultPreference>().result;

void main() {
  testWidgets('AC-19: on iPhone the answers are phone (primary), watch, no', (
    tester,
  ) async {
    await _asking(tester);

    expect(actionLabels(tester), [
      for (final (label, _) in _iPhoneAnswers) label,
    ]);
    expect(
      find.widgetWithText(PrimaryActionButton, _Labels.yesOnPhoneLabel),
      findsOneWidget,
    );
  });

  testWidgets('AC-19: on Android the answers are Yes and No only', (
    tester,
  ) async {
    await _asking(tester, WarningDestination.phone);

    expect(actionLabels(tester), [_Labels.yesLabel, _Labels.noLabel]);
  });

  for (final (label, result) in _iPhoneAnswers) {
    testWidgets('AC-20: "$label" saves $result and moves on', (tester) async {
      await _asking(tester);

      await tapAction(tester, label);

      expect(_saved(tester), result);
      final isFelt = result != WarningTestResult.notFelt;
      expect(
        find.text(WarningTestContent.feltTitle),
        isFelt ? findsOne : findsNothing,
      );
      expect(find.byType(ThingsToCheck), isFelt ? findsNothing : findsOne);
    });
  }

  testWidgets('AC-20: Android Yes saves felt on your phone', (tester) async {
    await _asking(tester, WarningDestination.phone);

    await tapAction(tester, _Labels.yesLabel);

    expect(_saved(tester), WarningTestResult.feltOnPhone);
  });

  testWidgets('AC-21: felt on phone shows the happy cat and the phone line; '
      'Done returns to Warnings with the new result', (tester) async {
    await _asking(tester);
    await tapAction(tester, _Labels.yesOnPhoneLabel);

    final cat = tester.widget<ScaredyCatLogo>(find.byType(ScaredyCatLogo));
    expect(cat.expression, LogoExpression.happy);
    expect(find.text(WarningTestContent.feltOnPhone), findsOneWidget);
    expect(actionLabels(tester), [_Labels.doneLabel]);

    await tapAction(tester, _Labels.doneLabel);
    expect(testScreen, findsNothing);
    expect(testRowResult(tester), 'Felt on your phone');
  });

  testWidgets('AC-21: felt on watch shows the watch line', (tester) async {
    await _asking(tester);
    await tapAction(tester, _Labels.yesOnWatchLabel);

    expect(find.text(WarningTestContent.feltOnWatch), findsOneWidget);
    expect(find.text(WarningTestContent.feltOnPhone), findsNothing);
  });

  testWidgets('AC-22: not felt shows the header, Things to check, Test again '
      'and Done; Test again sends a new test', (tester) async {
    final app = await _asking(tester);
    await tapAction(tester, _Labels.noLabel);

    expect(find.text(WarningTestMessages.notFelt.text), findsOneWidget);
    expect(find.text(ThingsToCheck.heading), findsOneWidget);
    expect(actionLabels(tester), [_Labels.testAgainLabel, _Labels.doneLabel]);

    await tapAction(tester, _Labels.testAgainLabel);
    expect(app.warningTestSender.sends, hasLength(2));
    expect(find.text(WarningTestCountdown.lockNow), findsOneWidget);
    await app.unmount(tester);
  });

  testWidgets('AC-29: a failed save still moves on, and Warnings shows the '
      'save error after Done', (tester) async {
    final app = await _asking(tester);
    app.preferenceStore.failWrites = true;

    await tapAction(tester, _Labels.yesOnWatchLabel);
    expect(find.text(WarningTestContent.feltOnWatch), findsOneWidget);

    await tapAction(tester, _Labels.doneLabel);
    expect(find.text(SettingsSaveErrorCard.message.text), findsOneWidget);
    expect(testRowResult(tester), 'Not tested yet');
  });
}
