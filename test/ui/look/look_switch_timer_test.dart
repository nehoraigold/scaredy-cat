import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import '../../fakes/long_movies.dart';
import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../screens/dot_drag_harness.dart' show DotFinger;
import '../screens/end_movie_harness.dart' show openEndMenu;
import '../screens/skip_arrows_harness.dart' show withRuntime;
import '../screens/step_picker_harness.dart' show holdArrow, stepOption;
import '../timer_harness.dart' show tapPlaybackControl, tickTo;
import 'look_harness.dart';
import 'look_timer.dart';

/// The timer at [position], then [andThen].
ReachState _timer(
  Duration position, [
  Future<void> Function(WidgetTester tester)? andThen,
]) => (tester, look) async {
  final app = await startLookTimer(tester, look, withRuntime);
  await tickTo(tester, app, position);
  await andThen?.call(tester);
  return app;
};

Future<void> _markAnOption(WidgetTester tester) async {
  await holdArrow(tester, skipBack);
  final finger = await tester.press(stepOption(15));
  addTearDown(finger.cancel);
  await tester.pumpAndSettle();
}

Future<LookHarness> _heldDot(WidgetTester tester, AppLook look) async {
  final app = await startLookTimer(tester, look, longMovie);
  await tickTo(tester, app, minutes(20));
  final finger = await DotFinger.hold(tester);
  addTearDown(finger.gesture.cancel);
  return app;
}

final _states = <String, ReachState>{
  'the timer at 0:00, which can\'t skip back': _timer(Duration.zero),
  'the running timer': _timer(seconds(30)),
  'an imminent jump scare': _timer(seconds(55)),
  'the timer paused exactly on a jump scare': _timer(
    seconds(60),
    tapPlaybackControl,
  ),
  'the timer after the last jump scare': _timer(seconds(150)),
  'the finished timer': _timer(seconds(180)),
  'the held dot and its halo': _heldDot,
  'the step picker with an option marked': _timer(seconds(30), _markAnOption),
  'the open End movie menu': _timer(seconds(30), openEndMenu),
};

void main() {
  _states.forEach((name, reach) {
    testWidgets('#541 AC-7, AC-9: $name follows the look in one frame', (
      tester,
    ) async {
      await expectSwitchesInOneFrame(tester, reach);
    });
  });
}
