import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/playback/end_movie_menu_button.dart';

import '../app_harness.dart';
import '../record_platform_messages.dart';
import 'end_movie_harness.dart';

/// Each menu state with its name. An action that does the same as with the
/// menu closed passes the same checks in both.
const menuStates = [('closed', false), ('open', true)];

/// Opens the menu if [isOpen], then forgets the taps so far and returns what
/// is announced from here on.
Future<List<String>> startListening(
  WidgetTester tester,
  AppHarness app, {
  required bool isOpen,
}) async {
  if (isOpen) await openEndMenu(tester);
  expect(isMenuOpen(tester), isOpen);
  app.tapFeedback.reset();
  return recordAnnouncements(tester);
}

/// Checks that the menu is closed, to see and to hear.
void expectMenuClosed(WidgetTester tester) {
  expect(isMenuOpen(tester), isFalse);
  expect(find.semantics.byLabel(EndMovieMenuButton.moreLabel), findsOne);
}

/// Checks the timer's time, whether it plays, and the haptics since
/// [startListening].
void expectTimer(
  AppHarness app, {
  required Duration elapsed,
  required bool isRunning,
  required int haptics,
}) {
  expect(app.clock.elapsed, elapsed);
  expect(app.clock.isRunning, isRunning);
  expect(app.tapFeedback.tapCount, haptics);
}
