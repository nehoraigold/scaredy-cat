import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie_load_failure.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/components/movies/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/components/movies/movie_row.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_background.dart';
import 'package:scaredy_cat/ui/components/status/status_view.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import '../../fakes/fake_movie_reader.dart';
import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../watch_movie.dart';

final _movie = SampleMovies.haunting;

/// The [ScreenBackground] that is the nearest ancestor of [content].
Finder _backgroundOf(Finder content) =>
    find.ancestor(of: content, matching: find.byType(ScreenBackground)).first;

/// The gradient that [background] paints.
Gradient? _paintedBy(WidgetTester tester, Finder background) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: background, matching: find.byType(DecoratedBox)).first,
  );
  return (box.decoration as BoxDecoration).gradient;
}

/// Checks that [screen]'s background paints [gradient], sits outside every
/// [SafeArea] and reaches the top of the viewport.
void _expectBackground(WidgetTester tester, Finder screen, Gradient gradient) {
  final background = find
      .descendant(of: screen, matching: find.byType(ScreenBackground))
      .first;
  expect(_paintedBy(tester, background), gradient);
  expect(
    find.ancestor(of: background, matching: find.byType(SafeArea)),
    findsNothing,
  );
  expect(tester.getTopLeft(background).dy, 0);
}

/// The opaque fill [screen]'s [Scaffold] paints.
Color _scaffoldFill(WidgetTester tester, Finder screen) => tester
    .widget<Material>(
      find
          .descendant(
            of: find.descendant(of: screen, matching: find.byType(Scaffold)),
            matching: find.byType(Material),
          )
          .first,
    )
    .color!;

Future<AppHarness> _openMovie(WidgetTester tester) async {
  final app = AppHarness(SampleMovies.two);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  return app;
}

void main() {
  testWidgets('#199 AC-5: the shell paints the background gradient', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    _expectBackground(
      tester,
      find.byType(AppShell),
      AppLook.standard.gradients.background,
    );
  });

  testWidgets('#199 AC-5: the idle Movie screen paints it too', (tester) async {
    await _openMovie(tester);

    _expectBackground(
      tester,
      find.byType(MovieScreen),
      AppLook.standard.gradients.background,
    );
  });

  testWidgets('#199 AC-6: the timer paints the fainter timer gradient', (
    tester,
  ) async {
    await _openMovie(tester);
    await watchMovie(tester);

    _expectBackground(
      tester,
      find.byType(MovieScreen),
      AppLook.standard.gradients.timerBackground,
    );
  });

  testWidgets('#199 AC-7: every scaffold paints the opaque surface', (
    tester,
  ) async {
    void expectSurface(Type screen) {
      final finder = find.byType(screen);
      final fill = _scaffoldFill(tester, finder);
      expect(fill, Theme.of(tester.element(finder)).colorScheme.surface);
      expect(fill.a, 1.0, reason: '$screen');
    }

    final app = AppHarness(SampleMovies.two);
    await app.pump(tester);
    expectSurface(AppShell);
    await app.openMovie(tester, _movie.title);
    expectSurface(MovieScreen);
    await watchMovie(tester);
    expectSurface(MovieScreen);
  });

  testWidgets('#199 E-2: a pushed route is opaque mid-transition', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    await tester.tap(find.widgetWithText(MovieRow, _movie.title));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(_scaffoldFill(tester, find.byType(MovieScreen)).a, 1.0);
    await tester.pumpAndSettle();
  });

  testWidgets('#199 E-4: the load error and empty states show the gradient', (
    tester,
  ) async {
    await AppHarness.reading(
      FakeMovieReader.failing(const MovieNetworkFailure()),
    ).pump(tester);
    final error = find.byType(MovieLoadErrorView);
    expect(
      _paintedBy(tester, _backgroundOf(error)),
      AppLook.standard.gradients.background,
    );

    await AppHarness(const []).pump(tester);
    final empty = find.byType(StatusView);
    expect(
      _paintedBy(tester, _backgroundOf(empty)),
      AppLook.standard.gradients.background,
    );
  });
}
