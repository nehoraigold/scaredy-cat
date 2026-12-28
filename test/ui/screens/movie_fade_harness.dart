import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/bottom_fade.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../navigation/now_playing_harness.dart';
import '../watch_movie.dart';

/// Enough scares that the list scrolls on any phone.
final longMovie = movieWithScaresAt('Long Film', [
  for (var minute = 1; minute <= 12; minute++) seconds(minute * 60),
]);

/// Opens [longMovie]'s screen. With [barShowing], [nowPlayingMovie] plays
/// first, so the now-playing bar shows at the bottom.
Future<AppHarness> openLongMovie(
  WidgetTester tester, {
  bool barShowing = false,
  Movie? movie,
}) async {
  final shown = movie ?? longMovie;
  final app = AppHarness([nowPlayingMovie, shown]);
  await app.pump(tester);
  if (barShowing) {
    await app.openMovie(tester, nowPlayingMovie.title);
    await watchMovie(tester);
    await app.systemBack(tester);
  }
  await app.openMovie(tester, shown.title);
  return app;
}

/// Drags the Movie screen's list well past its end and lets it settle. The
/// drag starts near the top, because at large text the bar can cover the
/// list's center.
Future<void> scrollToEnd(WidgetTester tester) async {
  final top = tester.getRect(movieScrollable).topCenter;
  await tester.dragFrom(top + const Offset(0, 40), const Offset(0, -5000));
  await tester.pumpAndSettle();
}

final movieScrollable = find
    .descendant(of: find.byType(MovieScreen), matching: find.byType(Scrollable))
    .first;

final movieFade = find.descendant(
  of: find.byType(MovieScreen),
  matching: find.byType(BottomFade),
);

/// The painted fade itself, not the full-screen [Align] around it.
Rect fadeRect(WidgetTester tester) => tester.getRect(
  find.descendant(of: movieFade, matching: find.byType(DecoratedBox)),
);

Rect lastRowRect(WidgetTester tester) =>
    tester.getRect(find.byType(JumpScareTile).last);

/// The body's bottom padding under `extendBody`: the bar area.
double bodyBottomPadding(WidgetTester tester) =>
    MediaQuery.paddingOf(tester.element(movieFade)).bottom;

void usePhone(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
