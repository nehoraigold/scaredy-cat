import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/ui/components/glass/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/settings/settings_area_row.dart';
import 'package:scaredy_cat/ui/formatting/walkthrough/walkthrough_words.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen/about_menu_card.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/walkthrough_actions.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/warning_step.dart';

import '../app_harness.dart';
import 'settings_screen_harness.dart';

final walkthrough = find.byType(WalkthroughScreen);

/// The Settings row that opens the walkthrough.
final howItWorksRow = find.widgetWithText(
  SettingsAreaRow,
  AboutMenuCard.howItWorksTitle,
);

/// Each button of the walkthrough, by what it says.
final nextButton = _action(WalkthroughActions.nextLabel);
final doneButton = _action(WalkthroughActions.doneLabel);
final skipButton = _action(WalkthroughActions.skipLabel);
final tryButton = find.text(WarningStep.tryLabel);

/// The walkthrough's round Back button.
final headerBack = find.descendant(
  of: walkthrough,
  matching: find.byType(GlassIconButton),
);

Finder _action(String label) => find.descendant(
  of: find.byType(WalkthroughActions),
  matching: find.text(label),
);

/// Anything inside the walkthrough that [finder] matches.
Finder inWalkthrough(Finder finder) =>
    find.descendant(of: walkthrough, matching: finder);

/// Pumps [app], or one with no movies, opens the walkthrough from Settings
/// and goes on to [step].
Future<AppHarness> pumpWalkthrough(
  WidgetTester tester, {
  AppHarness? app,
  WalkthroughStep step = WalkthroughStep.warning,
}) async {
  final harness = app ?? AppHarness(const []);
  await harness.pump(tester);
  await openWalkthrough(tester);
  await goOnTo(tester, step);
  return harness;
}

/// From a tab, opens the walkthrough through Settings.
Future<void> openWalkthrough(WidgetTester tester) async {
  await tapBarTab(tester, SettingsScreen.heading);
  await tester.ensureVisible(howItWorksRow);
  await tester.pumpAndSettle();
  await tapAndSettle(tester, howItWorksRow);
}

/// From the first step, taps Next until [step] shows.
Future<void> goOnTo(WidgetTester tester, WalkthroughStep step) async {
  for (var moves = 0; moves < step.index; moves++) {
    await tapAndSettle(tester, nextButton);
  }
}

/// From step [from], taps the header Back until the first step shows.
Future<void> goBackToStart(
  WidgetTester tester, {
  required WalkthroughStep from,
}) async {
  for (var moves = 0; moves < from.index; moves++) {
    await tapAndSettle(tester, headerBack);
  }
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Taps [finder] twice with no frame between, then settles.
Future<void> doubleTapInOneFrame(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  // The first tap may already have covered or replaced it, which is the point.
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

/// Checks that the walkthrough shows [step] and no other.
void expectStep(WalkthroughStep step) {
  for (final each in WalkthroughStep.values) {
    expect(
      inWalkthrough(find.text(WalkthroughWords.title(each))),
      each == step ? findsOneWidget : findsNothing,
      reason: 'on $step, the title of $each',
    );
  }
}

/// Checks that the walkthrough is gone and the Settings tab takes taps again.
void expectBackOnSettings() {
  expect(walkthrough, findsNothing);
  expect(howItWorksRow.hitTestable(), findsOneWidget);
}

/// The walkthrough's scroll position.
ScrollPosition scrollPositionOf(WidgetTester tester) => tester
    .state<ScrollableState>(inWalkthrough(find.byType(Scrollable)).first)
    .position;
