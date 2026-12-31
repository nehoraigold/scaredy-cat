import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';

import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../record_platform_messages.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';

const _change = CustomSemanticsAction(label: 'change skip amount');

const _phones = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});

SemanticsFinder _node(String label) => find.semantics.byLabel(label);

/// The ids of the nodes the app moves screen reader focus to.
List<int> _recordFocus(WidgetTester tester) {
  final focused = <int>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final event = message! as Map<Object?, Object?>;
      if (event['type'] == 'focus') focused.add(event['nodeId']! as int);
      return null;
    },
  );
  addTearDown(
    () => messenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      null,
    ),
  );
  return focused;
}

Matcher _arrow(String label, {required bool isEnabled}) => isSemantics(
  label: label,
  isButton: true,
  hasEnabledState: true,
  isEnabled: isEnabled,
  hasTapAction: isEnabled,
  hasLongPressAction: true,
  onLongPressHint: _change.label,
  customActions: [_change],
);

void main() {
  testWidgets('#403 AC-31: each arrow reads its number and offers the choice '
      'as a long press and as an action, also while disabled', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await startWithSteps(
      tester,
      Duration.zero,
      back: 30,
      forward: 15,
    );

    for (final (label, group, isEnabled) in [
      ('Back 30 seconds', 'Skip back by', false),
      ('Forward 15 seconds', 'Skip forward by', true),
    ]) {
      expect(
        _node(label).evaluate().single,
        _arrow(label, isEnabled: isEnabled),
      );
      for (final (action, arguments) in [
        (SemanticsAction.longPress, null),
        (
          SemanticsAction.customAction,
          CustomSemanticsAction.getIdentifier(_change),
        ),
      ]) {
        app.tapFeedback.reset();
        await activate(tester, _node(label), action, arguments: arguments);
        expect(_node(group), findsOne);
        expect(app.tapFeedback.tapCount, 1);
        await activate(tester, _node(group), SemanticsAction.dismiss);
        expect(stepPicker, findsNothing);
      }
    }
    semantics.dispose();
  }, variant: _phones);

  testWidgets('#403 AC-31: the row still reads back, play/pause, forward, with '
      'nothing for the dots', (tester) async {
    final semantics = tester.ensureSemantics();
    await startSkippingAt(tester, seconds(90));

    final heard = [
      for (final node in tester.semantics.simulatedAccessibilityTraversal())
        '${node.label}${node.tooltip}',
    ];

    expect(heard.sublist(heard.indexOf(skipLabels.first)), [
      skipLabels.first,
      PlaybackControl.pauseLabel,
      skipLabels.last,
    ]);
    semantics.dispose();
  });

  for (final (arrow, step, group, announcement) in [
    (skipBack, 15, 'Skip back by', 'Back button skips 15 seconds'),
    (skipForward, 30, 'Skip forward by', 'Forward button skips 30 seconds'),
  ]) {
    testWidgets('#403 AC-32: "$group" is a radio group that takes focus, and '
        'picking announces "$announcement"', (tester) async {
      final semantics = tester.ensureSemantics();
      await startSkippingAt(tester, seconds(90));
      final focused = _recordFocus(tester);
      await holdArrow(tester, arrow);

      final picker = _node(group).evaluate().single;
      expect(focused, [picker.id]);
      expect(picker.role, SemanticsRole.radioGroup);
      for (final seconds in [30, 15, 5]) {
        expect(
          _node('$seconds seconds').evaluate().single,
          isSemantics(
            label: '$seconds seconds',
            isInMutuallyExclusiveGroup: true,
            hasCheckedState: true,
            isChecked: seconds == 5,
            hasTapAction: true,
          ),
        );
      }

      final announced = recordAnnouncements(tester);
      await activate(tester, _node('$step seconds'), SemanticsAction.tap);
      expect(stepPicker, findsNothing);
      expect(announced, [announcement]);
      expect(skipNumbers(tester), contains('$step'));
      semantics.dispose();
    });
  }

  for (final (name, label, action) in [
    ('the current number', '5 seconds', SemanticsAction.tap),
    ('dismiss', 'Skip back by', SemanticsAction.dismiss),
  ]) {
    testWidgets('#403 AC-32: activating $name closes the picker with no '
        'change or announcement', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = await startSkippingAt(tester, seconds(90));
      final before = timerState(tester, app);
      await holdArrow(tester, skipBack);
      final announced = recordAnnouncements(tester);

      await activate(tester, _node(label), action);

      expect(stepPicker, findsNothing);
      expect(timerState(tester, app), before);
      expect(announced, isEmpty);
      semantics.dispose();
    });
  }

  testWidgets('#403 AC-33: a screen reader that activates play/pause also '
      'closes the picker', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await startSkippingAt(tester, seconds(90));
    await holdArrow(tester, skipBack);

    await activate(
      tester,
      find.semantics.byPredicate(
        (node) => node.tooltip == PlaybackControl.pauseLabel,
      ),
      SemanticsAction.tap,
    );

    expect(app.clock.isRunning, isFalse);
    expect(stepPicker, findsNothing);
    semantics.dispose();
  });
}
