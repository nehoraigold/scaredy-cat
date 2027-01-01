import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_idle_layout.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import '../../fakes/scare_at.dart';
import '../../fakes/sort_filter_movies.dart';
import '../components/skip_button_finders.dart';
import '../screens/end_movie_harness.dart'
    show confirmEnd, endSheet, openEndSheet, selectionOf;
import '../screens/movie_timer_harness.dart' show phone, useSurface;
import '../screens/movies_screen_harness.dart';
import '../screens/skip_arrows_harness.dart' show withRuntime;
import '../screens/step_picker_harness.dart'
    show holdArrow, skipNumbers, stepOption, stepPicker;
import '../timer_harness.dart' show tapPlaybackControl, tickTo;
import 'look_harness.dart';
import 'look_timer.dart';
import 'made_up_palette.dart';

final _many = [
  for (var i = 10; i < 40; i++)
    movieWithScaresAt('Movie $i', [
      for (var scare = 1; scare <= 20; scare++) seconds(scare * 30),
    ]),
];

Future<LookHarness> _pump(WidgetTester tester, List<Movie> movies) async {
  useSurface(tester, phone, textScale: 1);
  final app = LookHarness(movies);
  await app.pump(tester);
  await tester.pumpAndSettle();
  return app;
}

/// Switches to the made-up look, in one frame and then settled.
Future<void> _switch(WidgetTester tester, LookHarness app) async {
  await app.switchTo(tester, madeUpLook);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

ScrollPosition _positionOf(WidgetTester tester, Finder scrollable) =>
    tester.state<ScrollableState>(scrollable).position;

void main() {
  testWidgets('#541 AC-11: the Movies list keeps its scroll position', (
    tester,
  ) async {
    final app = await _pump(tester, _many);
    await tester.drag(moviesScrollable, const Offset(0, -500));
    await tester.pumpAndSettle();
    final pixels = _positionOf(tester, moviesScrollable).pixels;
    final titles = shownTitles(tester);
    expect(pixels, greaterThan(100));

    await _switch(tester, app);

    expect(_positionOf(tester, moviesScrollable).pixels, pixels);
    expect(shownTitles(tester), titles);
  });

  testWidgets('#541 AC-11: the Movie page keeps its scroll position, and Back '
      'returns to the list as it was', (tester) async {
    final app = await _pump(tester, _many);
    await app.openMovie(tester, _many.first.title);
    final page = find
        .descendant(
          of: find.byType(MovieIdleLayout),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.drag(page, const Offset(0, -300));
    await tester.pumpAndSettle();
    final pixels = _positionOf(tester, page).pixels;
    expect(pixels, greaterThan(100));

    await _switch(tester, app);

    expect(_positionOf(tester, page).pixels, pixels);
    await app.systemBack(tester);
    expect(find.byType(MovieIdleLayout), findsNothing);
    expect(find.byType(MovieRow), findsWidgets);
  });

  testWidgets('#541 AC-11: search keeps its text, focus and cursor', (
    tester,
  ) async {
    final app = await _pump(tester, SortFilterMovies.all);
    await searchMovies(tester, 'alien');
    final input = tester.state<EditableTextState>(find.byType(EditableText));
    const cursor = TextSelection.collapsed(offset: 2);
    input.widget.controller.selection = cursor;
    await tester.pump();

    await _switch(tester, app);

    expect(
      tester.state<EditableTextState>(find.byType(EditableText)),
      same(input),
    );
    expect(searchFieldText(tester), 'alien');
    expect(input.widget.controller.selection, cursor);
    expect(input.widget.focusNode.hasFocus, isTrue);
    await searchMovies(tester, 'rec');
    expect(shownTitles(tester), ['[Rec]']);
  });

  testWidgets('#541 AC-11: an open scare row stays open and still closes', (
    tester,
  ) async {
    final app = await _pump(tester, [withRuntime]);
    await app.openMovie(tester, withRuntime.title);
    final row = find.byType(JumpScareTile).first;
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    final closedHeight = tester.getSize(row).height;
    await tester.tap(row);
    await tester.pumpAndSettle();
    final openHeight = tester.getSize(row).height;
    expect(openHeight, greaterThan(closedHeight));

    await _switch(tester, app);

    expect(tester.getSize(row).height, openHeight);
    await tester.tapAt(tester.getTopLeft(row) + const Offset(40, 20));
    await tester.pumpAndSettle();
    expect(tester.getSize(row).height, closedHeight);
  });

  testWidgets('#541 AC-11: an open step picker stays open and still picks', (
    tester,
  ) async {
    useSurface(tester, phone, textScale: 1);
    final app = await startLookTimer(tester, AppLook.standard, withRuntime);
    await holdArrow(tester, skipBack);
    expect(stepPicker, findsOneWidget);

    await _switch(tester, app);

    expect(stepPicker, findsOneWidget);
    await tester.tap(stepOption(15));
    await tester.pumpAndSettle();
    expect(stepPicker, findsNothing);
    expect(skipNumbers(tester).first, '15');
  });

  testWidgets('#541 AC-11: an open sheet stays open and its action works', (
    tester,
  ) async {
    useSurface(tester, phone, textScale: 1);
    final app = await startLookTimer(tester, AppLook.standard, withRuntime);
    await openEndSheet(tester);

    await _switch(tester, app);

    expect(endSheet, findsOneWidget);
    await tester.tap(confirmEnd);
    await tester.pumpAndSettle();
    expect(endSheet, findsNothing);
    expect(selectionOf(tester).value, isNull);
  });

  testWidgets('#541 AC-12: a playing timer runs on through a switch and warns '
      'once, on time', (tester) async {
    final app = await startLookTimer(tester, AppLook.standard, withRuntime);
    await tickTo(tester, app, seconds(56));
    final clock = app.clock;

    await _switch(tester, app);

    expect(app.clock, same(clock));
    expect(clock.isRunning, isTrue);
    expect(app.alert.warned, isEmpty);
    for (var second = 57; second <= 62; second++) {
      await tickTo(tester, app, seconds(second));
    }
    expect(app.alert.warned, [withRuntime.jumpScares.first]);
  });

  testWidgets('#541 AC-12: a timer paused on a jump scare stays there and '
      'doesn\'t warn again', (tester) async {
    final app = await startLookTimer(tester, AppLook.standard, withRuntime);
    await tickTo(tester, app, seconds(60));
    await tapPlaybackControl(tester);
    final warned = [...app.alert.warned];

    await _switch(tester, app);

    expect(app.clock.isRunning, isFalse);
    expect(app.clock.elapsed, seconds(60));
    expect(app.alert.warned, warned);
  });
}
