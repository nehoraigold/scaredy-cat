import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/cards/expandable_card_row.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/things_to_check.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_actions.dart';

import 'warning_test_harness.dart';

/// The owner-approved text of #262, word for word.
const _iPhone = {
  'Focus is on': [
    'Swipe down from the top right and look at Focus. If one is on, turn it '
        'off.',
    'Or open Settings › Focus, pick it, and under Apps allow ScaredyCat.',
  ],
  'Vibration is off': ['Settings › Accessibility › Touch: turn on Vibration.'],
  'Notifications are off for ScaredyCat': [
    'Settings › Notifications › ScaredyCat: turn on Allow Notifications.',
  ],
  'Apple Watch': [
    'Warnings can show on your watch. To feel them there, open Settings › '
        'Sounds & Haptics on the watch and turn on Haptic Alerts.',
  ],
};

const _android = {
  'Notifications for ScaredyCat': [
    "Check ScaredyCat's notification settings: vibration must be on.",
  ],
};

/// Opens Not felt on a screen tall enough that no row sits under the bar.
Future<void> _notFelt(
  WidgetTester tester,
  WarningDestination destination,
) async {
  tester.view.physicalSize = const Size(360, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = await pumpWarningTest(tester, destination: destination);
  await reachQuestion(tester, app);
  await tapAction(tester, WarningTestActions.noLabel);
}

List<String> _rowTitles(WidgetTester tester) => [
  for (final row in tester.widgetList<ExpandableCardRow>(
    find.descendant(
      of: find.byType(ThingsToCheck),
      matching: find.byType(ExpandableCardRow),
    ),
  ))
    row.semanticsLabel,
];

Future<void> _tapRow(WidgetTester tester, String title) async {
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
}

void _expectLines(Map<String, List<String>> checks, Matcher matcher) {
  for (final lines in checks.values) {
    for (final line in lines) {
      expect(find.text(line), matcher, reason: line);
    }
  }
}

void main() {
  testWidgets('AC-23: on iPhone, the #262 rows in order, word for word, all '
      'closed', (tester) async {
    await _notFelt(tester, WarningDestination.phoneOrWatch);

    expect(_rowTitles(tester), _iPhone.keys.toList());
    _expectLines(_iPhone, findsNothing);
    for (final title in _iPhone.keys) {
      await _tapRow(tester, title);
    }
    _expectLines(_iPhone, findsOneWidget);
  });

  testWidgets('AC-24: on Android, one notifications row and no iPhone or '
      'Apple Watch rows', (tester) async {
    await _notFelt(tester, WarningDestination.phone);

    expect(_rowTitles(tester), _android.keys.toList());
    await _tapRow(tester, _android.keys.single);
    _expectLines(_android, findsOneWidget);
    expect(find.text('Apple Watch'), findsNothing);
  });

  testWidgets('AC-25: a tap opens a row, another closes it, and rows open on '
      'their own', (tester) async {
    await _notFelt(tester, WarningDestination.phoneOrWatch);
    final focusLine = _iPhone['Focus is on']!.first;
    final watchLine = _iPhone['Apple Watch']!.single;

    await _tapRow(tester, 'Focus is on');
    expect(find.text(focusLine), findsOneWidget);
    expect(find.text(watchLine), findsNothing);

    await _tapRow(tester, 'Apple Watch');
    expect(find.text(focusLine), findsOneWidget);
    expect(find.text(watchLine), findsOneWidget);

    await _tapRow(tester, 'Focus is on');
    expect(find.text(focusLine), findsNothing);
    expect(find.text(watchLine), findsOneWidget);
  });
}
