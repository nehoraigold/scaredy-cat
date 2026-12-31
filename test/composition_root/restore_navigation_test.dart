import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/settings/settings_area_builders.dart';
import 'package:scaredy_cat/ui/settings/settings_menu.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../fakes/scare_at.dart';
import '../fakes/settings_platforms.dart';
import '../ui/navigation/screen_slide_harness.dart';
import '../ui/navigation/search_from_any_tab_harness.dart';
import '../ui/screens/end_movie_harness.dart';
import '../ui/screens/settings_screen_harness.dart';
import 'restoring_app.dart';
import 'saved_session_app.dart';

final _movieScreen = find.byType(MovieScreen);
final _movieRow = find.byType(MovieRow);

/// The app 30 s after [sessionMovie] played at 1:00, its list held back.
Future<(RestoringApp, Completer<void>)> _launchWaiting(
  WidgetTester tester,
) async {
  final app = RestoringApp();
  app.harness.settingsMenu = SettingsMenu.of(
    settingsAreaBuilders,
    SettingsPlatforms.android,
  );
  final list = app.harness.reader.held = Completer();
  await app.save();
  await app.launch(tester, away: seconds(30));
  return (app, list);
}

/// The Movies loading dots never settle, so this pumps past any transition.
Future<void> _pumpPastTransitions(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(AppMotion.screenEnter * 2);
}

Future<void> _expectRestoredWithoutJump(WidgetTester tester) async {
  await tester.pumpAndSettle();
  expect(_movieScreen, findsNothing);
  expect(selectionOf(tester).value, sessionMovie);
  expect(playbackOf(tester).elapsed, seconds(90));
}

void main() {
  testWidgets('#402 AC-29: the timer cuts in, and no frame shows the list', (
    tester,
  ) async {
    final app = RestoringApp();
    final takeBack = app.scheduler.heldTakeBack = Completer();
    await app.save();
    await app.launch(tester, away: seconds(30));
    await tester.pump(seconds(1));
    expect(loadingView, findsOneWidget);
    expect(find.byType(MovieRow, skipOffstage: false), findsNothing);

    takeBack.complete();
    await tester.pump();

    expect(slideOpacity(tester, _movieScreen), 1);
    expect(slideOffset(tester, _movieScreen), 0);
    expect(elapsedLine(seconds(90)), findsOneWidget);
    for (var frame = 0; frame < 30; frame++) {
      expect(_movieRow, findsNothing);
      await tester.pump(const Duration(milliseconds: 16));
    }
  });

  testWidgets('#402 AC-30: one Back slides the timer out to Movies, where '
      'the now-playing bar shows it', (tester) async {
    final app = RestoringApp();
    await app.save();
    await app.launch(tester, away: seconds(30));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(halfExit);
    final midway = slideOpacity(tester, _movieScreen);
    expect(isStrictlyBetween(midway, 0, 1), isTrue, reason: '$midway');
    await tester.pumpAndSettle();
    expect(_movieScreen, findsNothing);
    expect(_movieRow, findsOneWidget);
    expect(nowPlayingBars, findsOneWidget);
    expect(playbackOf(tester).elapsed, seconds(90));

    await tester.tap(_movieRow);
    await tester.pump();
    await tester.pump();
    expect(slideOpacity(tester, _movieScreen), 0);
    await tester.pumpAndSettle();
    expect(timer, findsOneWidget);
  });

  testWidgets('#402 AC-31: on Settings nothing jumps, then or on returning', (
    tester,
  ) async {
    final (_, list) = await _launchWaiting(tester);
    await tapBarTab(tester, SettingsScreen.heading);

    list.complete();
    await _expectRestoredWithoutJump(tester);
    expect(nowPlayingBars, findsOneWidget);

    await tapBarTab(tester, allTabs.first);
    expect(_movieRow, findsOneWidget);
    expect(_movieScreen, findsNothing);
  });

  testWidgets('#402 AC-31: on a pushed Settings area nothing jumps', (
    tester,
  ) async {
    final (app, list) = await _launchWaiting(tester);
    await tapBarTab(tester, SettingsScreen.heading);
    await openArea(tester, GeneralArea.title);

    list.complete();
    await _expectRestoredWithoutJump(tester);
    expect(find.byType(SettingsAreaScreen), findsOneWidget);
    expect(nowPlayingBars, findsOneWidget);

    await app.harness.systemBack(tester);
    await tapBarTab(tester, allTabs.first);
    expect(_movieScreen, findsNothing);
  });

  testWidgets('#402 AC-31: while searching nothing jumps, then or on closing', (
    tester,
  ) async {
    final (_, list) = await _launchWaiting(tester);
    await tester.tap(searchButton);
    await _pumpPastTransitions(tester);

    list.complete();
    await _expectRestoredWithoutJump(tester);

    searchOf(tester).close();
    await tester.pumpAndSettle();
    expect(_movieScreen, findsNothing);
    expect(nowPlayingBars, findsOneWidget);
  });

  testWidgets('#402 AC-31: back on Movies with search closed by then, the '
      'timer opens', (tester) async {
    final (_, list) = await _launchWaiting(tester);
    await tapBarTab(tester, SettingsScreen.heading);
    await tester.tap(searchButton);
    await _pumpPastTransitions(tester);
    searchOf(tester).close();
    await _pumpPastTransitions(tester);

    list.complete();
    await tester.pump();

    expect(timer, findsOneWidget);
  });
}
