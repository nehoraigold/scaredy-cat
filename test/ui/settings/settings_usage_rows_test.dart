import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/settings/settings_selector_row.dart';
import 'package:scaredy_cat/ui/components/settings/settings_switch_row.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_actions.dart';
import 'package:scaredy_cat/ui/settings/warnings_area.dart';

import '../components/skip_button_finders.dart';
import '../screens/movie_warning_cards_harness.dart'
    show notNowButton, offerCard;
import '../screens/settings_screen_harness.dart';
import '../screens/step_picker_harness.dart';
import '../screens/walkthrough_harness.dart';
import '../screens/warning_test_harness.dart';
import '../timer_harness.dart';
import 'crash_reports_harness.dart';
import 'general_harness.dart';
import 'usage_data_harness.dart';

List<T> _widgets<T extends Widget>(WidgetTester tester) =>
    tester.widgetList<T>(find.byType(T)).toList();

/// The events that tapping [target] sends, all of them at once because no
/// movie plays.
Future<List<String>> _eventsOfTap(
  WidgetTester tester,
  UsageDataApp usage,
  Finder target,
) async {
  usage.sender.requests.clear();
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
  return usage.sentEvents;
}

Finder _option(SettingsSelectorRow row, String label) => find.descendant(
  of: find.widgetWithText(SettingsSelectorRow, row.title),
  matching: find.text(label),
);

/// What changing every control on the open screen sends, by the row's title:
/// each switch there and back, and each selector through all its options,
/// back to the first.
Future<Map<String, List<String>>> _changeEverything(
  WidgetTester tester,
  UsageDataApp usage,
) async {
  final events = <String, List<String>>{};
  for (final row in _widgets<SettingsSwitchRow>(tester)) {
    events[row.title] = [
      for (var tap = 0; tap < 2; tap++)
        ...await _eventsOfTap(tester, usage, find.text(row.title)),
    ];
  }
  for (final row in _widgets<SettingsSelectorRow>(tester)) {
    final labels = [
      ...row.labels.skip(row.selectedIndex + 1),
      ...row.labels.take(row.selectedIndex + 1),
    ];
    events[row.title] = [
      for (final label in labels)
        ...await _eventsOfTap(tester, usage, _option(row, label)),
    ];
  }
  return events;
}

void main() {
  testWidgets('#536 AC-13: each saved change of every control in Settings is '
      'one event named by its key, and Usage data is none', (tester) async {
    final usage = UsageDataApp.left();
    await usage.app.pump(tester);
    await tapBarTab(tester, SettingsScreen.heading);

    final events = <String, List<String>>{};
    for (final area in backendMenu.areas) {
      await openArea(tester, area.title);
      events.addAll(await _changeEverything(tester, usage));
      await usage.app.systemBack(tester);
    }

    expect(events, {
      'Spoiler-free': ['spoiler_free', 'spoiler_free'],
      'Crash reports': ['crash_reports', 'crash_reports'],
      'Usage data': isEmpty,
      'Warn me': List.filled(4, 'warning_lead_seconds'),
      'Warn me about': List.filled(2, 'warn_major_only'),
      'Reduce motion': List.filled(3, 'reduce_motion'),
      'Keep screen on': ['keep_screen_on', 'keep_screen_on'],
    });
  });

  testWidgets('#536 AC-14: Spoiler-free flipped in the walkthrough is one '
      'event', (tester) async {
    final usage = UsageDataApp.left();
    await pumpWalkthrough(
      tester,
      app: usage.app,
      step: WalkthroughStep.spoilerFree,
    );

    await tapSpoilerFree(tester);

    expect(usage.sentEvents, ['spoiler_free']);
  });

  testWidgets('#536 AC-15: tapping the selected option is no '
      'event', (tester) async {
    final usage = UsageDataApp.left();
    await usage.app.pump(tester);
    await tapBarTab(tester, SettingsScreen.heading);
    await openArea(tester, WarningsArea.title);

    final selectors = _widgets<SettingsSelectorRow>(tester);
    expect(selectors, isNotEmpty);
    for (final row in selectors) {
      final selected = _option(row, row.labels[row.selectedIndex]);
      expect(await _eventsOfTap(tester, usage, selected), isEmpty);
    }
  });

  testWidgets('#536 AC-15: choosing a skip amount is no event', (tester) async {
    final usage = UsageDataApp.left();
    await usage.watch(tester);
    await tapPlaybackControl(tester);
    usage.sender.requests.clear();

    await pickStep(tester, skipForward, 30);

    expect(skipNumbers(tester), ['5', '30']);
    expect(usage.sentEvents, isEmpty);
  });

  testWidgets('#536 AC-15: answering the background warning test is no '
      'event', (tester) async {
    final usage = UsageDataApp.left();
    usage.app.backgroundWarningPermission.access =
        BackgroundWarningAccess.allowed;
    await usage.app.pump(tester);
    await tapBarTab(tester, SettingsScreen.heading);
    await openArea(tester, WarningsArea.title);
    await openWarningTest(tester);
    await reachQuestion(tester, usage.app);

    await tapAction(tester, WarningTestActions.noLabel);
    await tapAction(tester, WarningTestActions.doneLabel);

    expect(testRowResult(tester), 'Not felt');
    expect(usage.sentEvents, isEmpty);
    expect(await usage.savedEvents(), isEmpty);
  });

  testWidgets('#536 AC-15: dismissing the test offer is no '
      'event', (tester) async {
    final usage = UsageDataApp.left();
    usage.app.backgroundWarningPermission.access =
        BackgroundWarningAccess.allowed;
    await usage.openMovie(tester);
    expect(offerCard, findsOneWidget);

    expect(await _eventsOfTap(tester, usage, notNowButton), isEmpty);

    expect(offerCard, findsNothing);
  });
}
