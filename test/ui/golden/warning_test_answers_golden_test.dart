import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_actions.dart';

import '../screens/warning_test_harness.dart';
import 'golden_test_case.dart';

typedef _Labels = WarningTestActions;

/// Opens the test for [destination] and lets it come due, so it asks.
Future<void> _asking(
  WidgetTester tester, [
  WarningDestination destination = WarningDestination.phoneOrWatch,
]) async {
  final app = await pumpWarningTest(tester, destination: destination);
  await reachQuestion(tester, app);
}

/// [_asking], then answers [label].
Future<void> _answered(
  WidgetTester tester,
  String label, [
  WarningDestination destination = WarningDestination.phoneOrWatch,
]) async {
  await _asking(tester, destination);
  await tapAction(tester, label);
}

void _scaleText(WidgetTester tester) {
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  testGolden(
    'AC-42: the question on iPhone',
    goldenFile: 'goldens/warning_test_question_iphone.png',
    pumpState: _asking,
  );

  testGolden(
    'AC-42: the question on Android',
    goldenFile: 'goldens/warning_test_question_android.png',
    pumpState: (tester) => _asking(tester, WarningDestination.phone),
  );

  testGolden(
    'AC-42: felt on the phone',
    goldenFile: 'goldens/warning_test_felt_phone.png',
    pumpState: (tester) => _answered(tester, _Labels.yesOnPhoneLabel),
  );

  testGolden(
    'AC-42: felt on the watch',
    goldenFile: 'goldens/warning_test_felt_watch.png',
    pumpState: (tester) => _answered(tester, _Labels.yesOnWatchLabel),
  );

  testGolden(
    'AC-42: not felt on iPhone, every check closed',
    goldenFile: 'goldens/warning_test_not_felt.png',
    pumpState: (tester) => _answered(tester, _Labels.noLabel),
  );

  testGolden(
    'AC-42: not felt on iPhone with Focus open',
    goldenFile: 'goldens/warning_test_not_felt_open.png',
    pumpState: (tester) async {
      await _answered(tester, _Labels.noLabel);
      await tester.tap(find.text('Focus is on'));
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    'AC-42: not felt on Android',
    goldenFile: 'goldens/warning_test_not_felt_android.png',
    pumpState: (tester) =>
        _answered(tester, _Labels.noLabel, WarningDestination.phone),
  );

  testGolden(
    'AC-44: the question at 2x text',
    goldenFile: 'goldens/warning_test_question_2x.png',
    pumpState: (tester) async {
      await _asking(tester);
      _scaleText(tester);
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    'AC-44: not felt at 2x text',
    goldenFile: 'goldens/warning_test_not_felt_2x.png',
    pumpState: (tester) async {
      await _answered(tester, _Labels.noLabel);
      _scaleText(tester);
      await tester.pumpAndSettle();
    },
  );
}
