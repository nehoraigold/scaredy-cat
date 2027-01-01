import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/card_row_ink.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

import '../../fakes/movie_builder.dart';
import '../material_app_harness.dart';
import '../pressed_fill_probe.dart';
import 'movies_screen_harness.dart';

final _alien = buildMovie(title: 'Alien', year: '1979');
final _jaws = buildMovie(title: 'Jaws', year: '1975');
const _homeIndicator = 34.0;

final _movieScreens = find.byType(MovieScreen, skipOffstage: false);

void main() {
  testWidgets('AC-13: a row tap opens that movie once, and a rapid double '
      'tap opens one Movie screen', (tester) async {
    await pumpMoviesScreen(tester, [_alien, _jaws]);

    final row = movieCardFor(_jaws.title);
    await tester.tap(row);
    await tester.tap(row, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(_movieScreens, findsOneWidget);
    expect(tester.widget<MovieScreen>(_movieScreens).movie, _jaws);
  });

  testWidgets('AC-14: a row is one button node with the title, year and '
      'count, and the chevron is not read', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpMoviesScreen(tester, [_alien]);

    final node = tester.getSemantics(find.byType(MovieRow));
    expect(
      node,
      matchesSemantics(
        label: 'Alien, 1979, No jump scares',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(node.childrenCount, 0);
    handle.dispose();
  });

  testWidgets('AC-15: the row ink is silent, splashless and pressed in '
      'rowPressed', (tester) async {
    await pumpMoviesScreen(tester, [_alien]);

    final row = find.byType(CardRowInk);
    final ink = silentInkIn(tester, row);
    expect(ink.enableFeedback, isFalse);
    expect(ink.splashFactory, NoSplash.splashFactory);
    expect(ink.highlightColor, AppSurfaceColors.noInkHighlight);

    final press = await tester.startGesture(tester.getCenter(row));
    await tester.pump(kPressTimeout);
    await tester.pumpAndSettle();
    expect(
      paintedFillColor(tester, pressedFillIn(row)),
      AppLook.standard.surface.rowPressed,
    );
    await press.up();
  });

  testWidgets('AC-19: scrolled to the end, the card ends screenEdge plus '
      'the bottom inset above the screen edge', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: _homeIndicator);
    addTearDown(tester.view.reset);
    await pumpInMaterialApp(
      tester,
      const MoviesScreen(),
      movies: [for (var i = 0; i < 20; i++) buildMovie(title: 'M $i')],
    );

    // Twice: the lazy list (#326) estimates its length until the last row is
    // built, so the first drag can stop short of the true end.
    for (var drag = 0; drag < 2; drag++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -5000));
      await tester.pumpAndSettle();
    }

    final screenBottom = tester.getBottomLeft(find.byType(MoviesScreen)).dy;
    expect(
      screenBottom - tester.getBottomLeft(find.byType(MovieRow).last).dy,
      AppSpacing.screenEdge + _homeIndicator,
    );
  });
}
