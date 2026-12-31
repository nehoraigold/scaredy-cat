import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/navigation/bottom_bar/floating_bottom_bar.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/things_to_check.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_actions.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_content.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_countdown.dart';

import 'settings_screen_harness.dart';
import 'warning_test_harness.dart';

typedef _Labels = WarningTestActions;

final _content = find.byType(WarningTestContent);

Future<void> _notFelt(WidgetTester tester) async {
  final app = await pumpWarningTest(
    tester,
    destination: WarningDestination.phoneOrWatch,
  );
  await reachQuestion(tester, app);
  await tapAction(tester, _Labels.noLabel);
}

void main() {
  testWidgets('AC-35: each step is a live region; Waiting reads its words, '
      'never the seconds or "Movie progress"', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await pumpWarningTest(tester);
    expect(tester.getSemantics(_content), isSemantics(isLiveRegion: true));

    await sendTest(tester);
    expect(tester.getSemantics(_content), isSemantics(isLiveRegion: true));
    final waiting = tester.getSemantics(_content).label;
    expect(
      waiting,
      startsWith(
        '${WarningTestCountdown.lockNow}\n${WarningTestCountdown.arrivesSoon}',
      ),
    );
    await waitSeconds(tester, app, 1);
    expect(tester.getSemantics(_content).label, waiting);
    expect(waiting, isNot(contains(RegExp(r'^\d+$', multiLine: true))));
    expect(find.bySemanticsLabel(TimerRing.semanticsLabel), findsNothing);

    await returnWhenDue(tester, app);
    expect(tester.getSemantics(_content), isSemantics(isLiveRegion: true));
    expect(
      tester.getSemantics(_content).label,
      contains(WarningTestContent.questionTitle),
    );
    semantics.dispose();
  });

  testWidgets('AC-36: each check is one button with its expanded state, and '
      'the cat is never read', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await pumpWarningTest(
      tester,
      destination: WarningDestination.phoneOrWatch,
    );
    await reachQuestion(tester, app);
    expect(
      find.ancestor(
        of: find.byType(SvgPicture),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
    await tapAction(tester, _Labels.noLabel);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Focus is on')),
      isSemantics(
        label: 'Focus is on',
        isButton: true,
        hasExpandedState: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('AC-37: every bottom button is at least 56 dp tall', (
    tester,
  ) async {
    final app = await pumpWarningTest(
      tester,
      destination: WarningDestination.phoneOrWatch,
    );
    await reachQuestion(tester, app);

    final buttons = find.descendant(
      of: find.byType(WarningTestActions),
      matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
    );
    expect(buttons, findsNWidgets(3));
    for (final button in buttons.evaluate()) {
      expect(
        tester.getSize(find.byWidget(button.widget)).height,
        greaterThanOrEqualTo(56),
      );
    }
  });

  testWidgets('AC-37: at 200% text the content scrolls and the buttons stay '
      'in the bottom bar', (tester) async {
    await _notFelt(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    final scroll = tester.state<ScrollableState>(
      find.descendant(of: testScreen, matching: find.byType(Scrollable)).first,
    );
    expect(scroll.position.maxScrollExtent, greaterThan(0));
    for (final label in [_Labels.testAgainLabel, _Labels.doneLabel]) {
      expect(
        find.descendant(
          of: find.byType(FloatingBottomBar),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-38: with reduce motion, a row opens at once', (tester) async {
    useReduceMotion(tester);
    await _notFelt(tester);

    await tester.tap(find.text('Focus is on'));
    await tester.pump();
    await tester.pump();

    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(find.textContaining('Swipe down from the top right'), findsOne);
  });

  testWidgets('AC-38: with reduce motion, a step change is a cut', (
    tester,
  ) async {
    useReduceMotion(tester);
    final app = await pumpWarningTest(tester);

    await tester.tap(find.text(_Labels.sendLabel));
    await tester.pump();
    await tester.pump();

    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(find.text(WarningTestCountdown.lockNow), findsOneWidget);
    expect(find.text(_Labels.sendLabel), findsNothing);
    expect(find.byType(ThingsToCheck), findsNothing);
    await app.unmount(tester);
  });
}
