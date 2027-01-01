import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/scare_at.dart';
import '../activate.dart';
import '../components/skip_button_finders.dart';
import '../record_platform_messages.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';
import 'step_picker_press_harness.dart';
import 'step_picker_slide_harness.dart';
import 'timer_nodes.dart';

/// Opens the back arrow's picker and presses 15, then 30 with a second finger.
Future<(TestGesture, TestGesture)> _pressTwo(WidgetTester tester) async {
  await holdArrow(tester, skipBack);
  final owner = await pressOption(tester, 15);
  final other = await pressOption(tester, 30);
  return (owner, other);
}

/// Opens the back arrow's picker with each of its screen reader actions.
final _screenReaderOpeners = <String, Future<void> Function(WidgetTester)>{
  'long press': (tester) => activate(
    tester,
    find.semantics.byLabel(skipLabels.first),
    SemanticsAction.longPress,
  ),
  '"change" action': (tester) => activateChangeSkip(tester, skipLabels.first),
};

void main() {
  testWidgets('#533 AC-22: a second finger never marks, and the first picks', (
    tester,
  ) async {
    final (_, store) = await startWatchingSaves(tester);
    final announced = recordAnnouncements(tester);
    final (owner, other) = await _pressTwo(tester);
    expectMarked(tester, 15);

    await other.slideTo(tester, 5);
    expectMarkedLook(tester, 15);
    await owner.lift(tester);
    await other.lift(tester);

    expect(stepPicker, findsNothing);
    expect(skipNumbers(tester), ['15', '5']);
    expect(store.calls, [savedStepNames[15]]);
    expect(announced, ['Back button skips 15 seconds']);
  });

  testWidgets('#533 AC-23: once a second finger taps 30, only that tap picks', (
    tester,
  ) async {
    final (_, store) = await startWatchingSaves(tester);
    final announced = recordAnnouncements(tester);
    await holdArrow(tester, skipBack);
    final owner = await pressOption(tester, 15);
    final five = tester.getCenter(stepOption(5));

    await tester.tap(stepOption(30));
    await tester.pumpAndSettle();
    await owner.slideToPlace(tester, five);
    await owner.lift(tester);

    expect(stepPicker, findsNothing);
    expect(skipNumbers(tester), ['30', '5']);
    expect(store.calls, [savedStepNames[30]]);
    expect(announced, ['Back button skips 30 seconds']);
  });

  testWidgets('#533 AC-24: a second finger stays a plain tap after the first '
      'lifts', (tester) async {
    await startSkippingAt(tester, seconds(90));
    final (owner, other) = await _pressTwo(tester);
    await owner.slideToPlace(tester, tester.getCenter(skipForward));
    await owner.lift(tester);

    await other.slideToPlace(
      tester,
      tester.getCenter(stepOption(30)) + const Offset(3, 0),
    );
    expectMarked(tester, null);
    await other.lift(tester);

    expect(stepPicker, findsNothing);
    expect(skipNumbers(tester), ['30', '5']);
  });

  testWidgets('#533 AC-24: after two fingers let go off the options, a third '
      'marks and picks', (tester) async {
    final app = await startSkippingAt(tester, seconds(90));
    final expectNothingPicked = watchForPicks(tester, app);
    final (owner, other) = await _pressTwo(tester);
    for (final finger in [owner, other]) {
      await finger.slideToPlace(tester, tester.getCenter(skipForward));
      await finger.lift(tester);
      expectMarked(tester, null);
    }
    expectMarkedLook(tester, null);
    expectNothingPicked();

    final third = await pressOption(tester, 30);
    expectMarkedLook(tester, 30);
    await third.lift(tester);
    expect(skipNumbers(tester), ['30', '5']);
  });

  testWidgets('#533 AC-25: while the opening finger is down, another marks '
      'nothing and the opening one still picks', (tester) async {
    final (_, store) = await startWatchingSaves(tester);
    final opening = await holdOpen(tester, skipBack);

    final other = await pressOption(tester, 15);
    expectMarked(tester, null);
    await opening.slideTo(tester, 30);
    expectMarked(tester, 30);
    await opening.lift(tester);
    await other.lift(tester);

    expect(stepPicker, findsNothing);
    expect(skipNumbers(tester), ['30', '5']);
    expect(store.calls, [savedStepNames[30]]);
  });

  for (final MapEntry(key: name, value: open) in _screenReaderOpeners.entries) {
    testWidgets("#533 AC-26: in a picker opened by a screen reader's $name, a "
        'press marks, slides and picks', (tester) async {
      final semantics = tester.ensureSemantics();
      await startSkippingAt(tester, seconds(90));
      await open(tester);
      expectOpenOver(tester, skipBack);

      final finger = await pressOption(tester, 15);
      expectMarkedLook(tester, 15);
      await finger.slideTo(tester, 30);
      expectMarkedLook(tester, 30);
      await finger.lift(tester);

      expect(stepPicker, findsNothing);
      expect(skipNumbers(tester), ['30', '5']);
      semantics.dispose();
    });
  }
}
