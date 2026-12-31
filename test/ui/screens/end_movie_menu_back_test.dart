import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

import '../../fakes/scare_at.dart';
import '../find_back_button.dart';
import '../timer_harness.dart';
import 'end_movie_harness.dart';

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);

void _expectLeftWithSessionRunning(WidgetTester tester) {
  expect(find.byType(MovieScreen), findsNothing);
  expect(find.byType(MoviesScreen), findsOneWidget);
  expect(_navigator(tester).canPop(), isFalse);
  expect(selectionOf(tester).value, same(endMovie));
  expect(playbackOf(tester).status, PlaybackStatus.playing);
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('"<" with the menu open leaves the timer in one tap', (
    tester,
  ) async {
    final app = await startWatching(tester, endMovie);
    await tickTo(tester, app, seconds(40));
    await openEndMenu(tester);

    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();

    _expectLeftWithSessionRunning(tester);
    expect(endSheet, findsNothing);
  });

  testWidgets('a fast double tap on "<" with the menu open pops only the '
      'timer', (tester) async {
    await startWatching(tester, endMovie);
    await openEndMenu(tester);

    await tester.tap(screenBackButton);
    await tester.tap(screenBackButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    _expectLeftWithSessionRunning(tester);
  });

  testWidgets('"<" with the menu closed still leaves in one tap', (
    tester,
  ) async {
    await startWatching(tester, endMovie);

    await tester.tap(screenBackButton);
    await tester.pumpAndSettle();

    _expectLeftWithSessionRunning(tester);
  });
}
