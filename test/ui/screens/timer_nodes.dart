import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';

import '../activate.dart';

/// What screen readers reach on the timer.
final ringNode = find.semantics.byLabel(TimerRing.semanticsLabel);
final playPauseNode = find.semantics.byPredicate(
  (node) =>
      node.tooltip == PlaybackControl.playLabel ||
      node.tooltip == PlaybackControl.pauseLabel,
);

/// An arrow's own action, which opens its picker.
const changeSkipAmount = CustomSemanticsAction(label: 'change skip amount');

/// Sends [changeSkipAmount] on the arrow called [label] and settles.
Future<void> activateChangeSkip(WidgetTester tester, String label) => activate(
  tester,
  find.semantics.byLabel(label),
  SemanticsAction.customAction,
  arguments: CustomSemanticsAction.getIdentifier(changeSkipAmount),
);
