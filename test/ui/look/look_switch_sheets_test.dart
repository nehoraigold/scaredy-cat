import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/scare_at.dart';
import '../../fakes/sort_filter_movies.dart';
import '../golden/precache_logos.dart';
import '../screens/content_labels_harness.dart'
    show goreMovie, labelTags, manyNames, pushLabelsPage;
import '../screens/end_movie_harness.dart'
    show endMenu, keepWatching, openEndMenu;
import '../screens/movie_timer_harness.dart' show phone, useSurface;
import '../screens/skip_arrows_harness.dart' show withRuntime;
import '../screens/sort_filter_harness.dart' show sortFilterButton;
import '../watch_movie.dart';
import 'look_harness.dart';
import 'look_timer.dart';
import 'made_up_palette.dart';

/// How to reach the screen under a sheet, and what opens the sheet there.
typedef _Sheet = ({ReachState reach, Finder opener});

final _sheets = <String, _Sheet>{
  'End movie': (
    reach: (tester, look) async {
      final app = await startLookTimer(tester, look, withRuntime);
      await openEndMenu(tester);
      return app;
    },
    opener: endMenu,
  ),
  'Switch movie': (
    reach: (tester, look) async {
      final app = await _pumped(tester, look);
      await app.openMovie(tester, withRuntime.title);
      await watchMovie(tester);
      await app.systemBack(tester);
      await app.openMovie(tester, SortFilterMovies.witch.title);
      return app;
    },
    opener: watchButton,
  ),
  'Sort and filter': (reach: _pumped, opener: sortFilterButton),
  'content label': (
    reach: (tester, look) async {
      final app = LookHarness([goreMovie()], look: look);
      await app.pump(tester);
      await pushLabelsPage(tester, manyNames);
      return app;
    },
    opener: labelTags,
  ),
};

Future<LookHarness> _pumped(WidgetTester tester, AppLook look) async {
  final app = LookHarness([withRuntime, SortFilterMovies.witch], look: look);
  await app.pump(tester);
  await tester.pumpAndSettle();
  return app;
}

ReachState _open(_Sheet sheet) => (tester, look) async {
  final app = await sheet.reach(tester, look);
  await tester.tap(sheet.opener);
  await tester.pumpAndSettle();
  return app;
};

Color? _scrim(WidgetTester tester) =>
    tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color;

void main() {
  final madeUpScrim = madeUpLook.surface.scrim;

  _sheets.forEach((name, sheet) {
    testWidgets('#541 AC-8, AC-9: the open $name sheet and its scrim follow '
        'the look in one frame', (tester) async {
      await expectSwitchesInOneFrame(tester, _open(sheet));
    });

    testWidgets('#541 AC-8: the scrim of an open $name sheet takes the new '
        'look\'s color', (tester) async {
      useSurface(tester, phone, textScale: 1);
      final app = await _open(sheet)(tester, AppLook.standard);
      expect(_scrim(tester), AppLook.standard.surface.scrim);

      await app.switchTo(tester, madeUpLook);

      expect(_scrim(tester), madeUpScrim);
    });

    testWidgets('#541 AC-8: a switch while the $name sheet opens ends in the '
        'new look', (tester) async {
      useSurface(tester, phone, textScale: 1);
      await precacheLogos(tester);
      final app = await sheet.reach(tester, AppLook.standard);
      await tester.tap(sheet.opener);
      await tester.pump();
      await tester.pump(AppMotion.sheet ~/ 2);
      await app.switchTo(tester, madeUpLook);
      await tester.pumpAndSettle();
      final switched = await appPixels(tester);
      await app.unmount(tester);

      await _open(sheet)(tester, madeUpLook);

      expectSamePicture(switched, await appPixels(tester));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('#541 AC-9: switching on consecutive frames ends in the last '
      'look', (tester) async {
    final reach = _open(_sheets['End movie']!);
    useSurface(tester, phone, textScale: 1);
    await precacheLogos(tester);
    final app = await reach(tester, AppLook.standard);
    final before = await appPixels(tester);
    for (final look in [madeUpLook, AppLook.standard, madeUpLook]) {
      await app.switchTo(tester, look);
    }
    final switched = await appPixels(tester);
    await app.unmount(tester);

    await reach(tester, madeUpLook);

    expect(listEquals(switched, before), isFalse);
    expectSamePicture(switched, await appPixels(tester));
    expect(tester.takeException(), isNull);
  });

  testWidgets('#541 AC-14: a sheet opened again after a switch has the new '
      'scrim', (tester) async {
    useSurface(tester, phone, textScale: 1);
    final app = await startLookTimer(tester, AppLook.standard, withRuntime);
    app.clock.tickAt(seconds(10));
    await openEndMenu(tester);
    await tester.tap(endMenu);
    await tester.pumpAndSettle();
    await tester.tap(keepWatching);
    await tester.pumpAndSettle();

    await app.switchTo(tester, madeUpLook);
    // The menu stayed open behind the sheet.
    await tester.tap(endMenu);
    await tester.pumpAndSettle();

    expect(_scrim(tester), madeUpScrim);
  });
}
