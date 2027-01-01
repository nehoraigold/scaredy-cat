import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

final watchButton = find.text(MovieScreen.watchLabel);

/// From an open Movie screen, taps Watch Movie and waits until the running
/// timer takes touches.
Future<void> watchMovie(WidgetTester tester) async {
  await tester.tap(watchButton);
  await settleTimerStart(tester);
}

/// Waits for the fade to a timer that just started, and until the timer stops
/// ignoring touches, which `pumpAndSettle` doesn't wait for.
Future<void> settleTimerStart(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(kDoubleTapTimeout);
}

/// From another movie's screen while one plays, taps Watch Movie and waits
/// for the switch sheet.
Future<void> openSwitchSheet(WidgetTester tester) async {
  await tester.tap(watchButton);
  await tester.pumpAndSettle();
}

/// Taps [label] on the open switch sheet and waits for what follows.
Future<void> chooseOnSwitchSheet(
  WidgetTester tester, {
  String label = SwitchMovieSheet.switchLabel,
}) async {
  await tester.tap(find.text(label));
  await settleTimerStart(tester);
}
