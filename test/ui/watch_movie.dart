import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/switch_movie_sheet.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

/// From an open Movie screen, taps Watch Movie and then Start on the Ready
/// screen, and waits until the Movie screen shows the running timer.
Future<void> watchMovie(WidgetTester tester) async {
  await openReadyScreen(tester);
  await tester.tap(find.text(ReadyScreen.startLabel));
  await tester.pumpAndSettle();
}

/// From an open Movie screen, taps Watch Movie and waits for the Ready
/// screen.
Future<void> openReadyScreen(WidgetTester tester) async {
  await tester.tap(find.text(MovieScreen.watchLabel));
  await tester.pumpAndSettle();
}

/// From another movie's screen while one plays, taps Watch Movie and waits
/// for the switch sheet.
Future<void> openSwitchSheet(WidgetTester tester) => openReadyScreen(tester);

/// Taps [label] on the open switch sheet and waits for what follows.
Future<void> chooseOnSwitchSheet(
  WidgetTester tester, {
  String label = SwitchMovieSheet.switchLabel,
}) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}
