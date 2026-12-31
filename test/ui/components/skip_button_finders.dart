import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/skip_button.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_controls.dart';

/// The arrows on the timer that move it back and forward.
final skipBack = find.byWidgetPredicate(
  (widget) => widget is SkipButton && widget.offset.isNegative,
);
final skipForward = find.byWidgetPredicate(
  (widget) => widget is SkipButton && !widget.offset.isNegative,
);

/// What screen readers call [skipBack] and [skipForward].
const skipLabels = ['Back 5 seconds', 'Forward 5 seconds'];

/// The number drawn in both arrows.
const skipNumber = '5';

bool isSkipEnabled(WidgetTester tester, Finder arrow) =>
    tester.widget<SkipButton>(arrow).onPressed != null;

/// Whether [skipBack] and [skipForward] are enabled.
List<bool> skipStates(WidgetTester tester) => [
  isSkipEnabled(tester, skipBack),
  isSkipEnabled(tester, skipForward),
];

/// Moves the timer by [seconds], a multiple of the arrows' step, with quick
/// taps on one arrow, one frame apart.
Future<void> skipBy(WidgetTester tester, int seconds) async {
  final step = MovieTimerControls.skip.inSeconds;
  assert(seconds % step == 0, '$seconds is not a whole number of taps');
  for (var tap = 0; tap < seconds.abs() ~/ step; tap++) {
    await tester.tap(seconds < 0 ? skipBack : skipForward);
    await tester.pump();
  }
}
