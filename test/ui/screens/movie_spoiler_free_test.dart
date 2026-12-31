import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/ui/components/jump_scares/no_jump_scares_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_level_card.dart';
import 'package:scaredy_cat/ui/components/jump_scares/scare_summary.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/scare_list_card.dart';

import '../../fakes/movie_builder.dart';
import '../app_harness.dart';
import '../settings/display_motion_harness.dart';
import '../settings/general_harness.dart';
import 'movie_page_harness.dart';
import 'settings_screen_harness.dart';

void _useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void _expectNoDescriptions() {
  for (final scare in mixedMovie.jumpScares) {
    expect(find.text(scare.description), findsNothing);
  }
}

/// Goes from the Movie page to General, flips Spoiler-free and comes back.
Future<void> _flipAndReopen(WidgetTester tester, AppHarness app) async {
  await app.systemBack(tester);
  await tapBarTab(tester, 'Settings');
  await openArea(tester, 'General');
  await tapSpoilerFree(tester);
  await app.systemBack(tester);
  await tapBarTab(tester, 'Movies');
  await app.openMovie(tester, mixedMovie.title);
}

void main() {
  testWidgets('#422 AC-14: off shows the counts and an open list of timed '
      'rows in movie order', (tester) async {
    await openMoviePage(tester, mixedMovie, spoilerFree: false);

    expectFullLook();
    expect(textsIn(tester, find.byType(ScareSummary)), [
      ...['3', 'Scares'],
      ...['1', 'Major'],
      ...['1', 'Minor'],
    ]);
    expect(find.text('Jump scares'), findsOneWidget);
    expect(listHeader, findsOneWidget);
    expect(rowTexts(tester), mixedRowsWithTimes);
    _expectNoDescriptions();
  });

  testWidgets('#422 AC-16: on shows the level over its label, and a closed '
      'list with no count', (tester) async {
    await openMoviePage(tester, mixedMovie, spoilerFree: true);

    expectSpoilerFreeLook();
    expect(textsIn(tester, find.byType(ScareLevelCard)), [
      'Tame',
      'Scare level',
    ]);
    expect(textsIn(tester, find.byType(ScareListCard)), ['Jump scares']);
    expect(find.textContaining(digits), findsNothing);
  });

  for (final (count, level) in [
    (5, 'Tame'),
    (6, 'Moderate'),
    (14, 'Moderate'),
    (15, 'Relentless'),
  ]) {
    for (final majorOnly in [false, true]) {
      testWidgets('#422 AC-17: $count scares is $level with all its rows, '
          'warning about ${majorOnly ? 'major only' : 'all'}', (tester) async {
        _useTallView(tester);
        final movie = movieWithScareCount(count);
        final app = AppHarness([movie]);
        await storeSpoilerFree(app, value: true);
        await app.preferenceStore.writeBool(
          ScareFilterPreference.key,
          value: majorOnly,
        );
        await app.pump(tester);
        await app.openMovie(tester, movie.title);

        expect(textsIn(tester, find.byType(ScareLevelCard)).first, level);
        await tapListHeader(tester);
        expect(scareRows, findsNWidgets(count));
      });
    }
  }

  testWidgets('#422 AC-18: on, the opened rows show only their type, and a '
      'tap toggles the description', (tester) async {
    await openMoviePage(tester, mixedMovie, spoilerFree: true);

    await tapListHeader(tester);
    expect(rowTexts(tester), mixedRowsWithoutTimes);
    expect(find.textContaining(digits), findsNothing);

    await tester.tap(find.text('Major'));
    await tester.pumpAndSettle();
    expect(find.text('Ghost in mirror'), findsOneWidget);
    expect(find.text('Door slams'), findsNothing);

    await tester.tap(find.text('Major'));
    await tester.pumpAndSettle();
    _expectNoDescriptions();
  });

  for (final spoilerFree in [false, true]) {
    final mode = spoilerFree ? 'on' : 'off';

    testWidgets('#422 AC-19: $mode, closing the list closes the descriptions '
        'opened in it', (tester) async {
      await openMoviePage(tester, mixedMovie, spoilerFree: spoilerFree);
      if (spoilerFree) await tapListHeader(tester);
      await tester.tap(find.text('Major').last);
      await tester.pumpAndSettle();
      expect(find.text('Ghost in mirror'), findsOneWidget);

      await tapListHeader(tester);
      expect(scareRows, findsNothing);
      _expectNoDescriptions();

      await tapListHeader(tester);
      expect(scareRows, findsNWidgets(3));
      _expectNoDescriptions();
    });

    testWidgets('#422 AC-22: $mode, the list starts '
        '${spoilerFree ? 'closed' : 'open'} on every visit', (tester) async {
      final app = await openMoviePage(
        tester,
        mixedMovie,
        spoilerFree: spoilerFree,
      );
      await tapListHeader(tester);
      expect(scareRows, spoilerFree ? findsNWidgets(3) : findsNothing);

      await app.systemBack(tester);
      await app.openMovie(tester, mixedMovie.title);

      expect(scareRows, spoilerFree ? findsNothing : findsNWidgets(3));
    });

    testWidgets('#422 AC-24: $mode, a movie with no scares only says so', (
      tester,
    ) async {
      await openMoviePage(
        tester,
        buildMovie(title: 'Quiet Film'),
        spoilerFree: spoilerFree,
      );

      expect(find.byType(NoJumpScaresCard), findsOneWidget);
      expect(find.byType(ScareSummary), findsNothing);
      expect(find.byType(ScareLevelCard), findsNothing);
      expect(find.byType(ScareListCard), findsNothing);
      expect(find.text(MovieScreen.watchLabel), findsNothing);
    });
  }

  testWidgets('#422 AC-25: a change applies the next time the page opens', (
    tester,
  ) async {
    final app = AppHarness([mixedMovie])..settingsMenu = shippedMenu;
    await app.pump(tester);
    await app.openMovie(tester, mixedMovie.title);
    expectFullLook();

    await _flipAndReopen(tester, app);
    expectSpoilerFreeLook();

    await _flipAndReopen(tester, app);
    expectFullLook();
    expect(rowTexts(tester), mixedRowsWithTimes);
  });

  testWidgets('#498 E-4: after each change, a reopened page shows and reads '
      'the type only, then the type and time', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = AppHarness([mixedMovie])..settingsMenu = shippedMenu;
    await app.pump(tester);
    await app.openMovie(tester, mixedMovie.title);
    expectRowsShownAndRead(tester, mixedRowsWithTimes);

    await _flipAndReopen(tester, app);
    await tapListHeader(tester);
    expectRowsShownAndRead(tester, mixedRowsWithoutTimes);

    await _flipAndReopen(tester, app);
    expectRowsShownAndRead(tester, mixedRowsWithTimes);
    semantics.dispose();
  });
}
