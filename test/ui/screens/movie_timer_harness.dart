import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_controls.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_dial.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../app_harness.dart';

const phone = Size(360, 640);

/// Too short for the ring and what's under it at 2x text.
const shortPhone = Size(360, 400);
const landscapePhone = Size(640, 360);

/// Makes the test view [size] in logical pixels, at [pixelRatio] and with text
/// scaled by [textScale], and undoes it after the test.
void useSurface(
  WidgetTester tester,
  Size size, {
  double textScale = 2,
  double pixelRatio = 1,
}) {
  tester.view.physicalSize = size * pixelRatio;
  tester.view.devicePixelRatio = pixelRatio;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Opens [movie], starts its timer through the Ready screen, and moves the
/// clock to [elapsed]. Scrolls only on the screens before the timer. The tap
/// count starts back at zero, so tests count only timer-control taps.
Future<AppHarness> startTimer(
  WidgetTester tester,
  Movie movie, {
  required Duration elapsed,
}) async {
  final app = AppHarness([movie]);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
  await tester.scrollUntilVisible(find.text(MovieScreen.watchLabel), 100);
  await _tapReachable(tester, find.text(MovieScreen.watchLabel));
  await _tapReachable(tester, find.text(ReadyScreen.startLabel));
  app.tapFeedback.reset();
  app.clock.tickAt(elapsed);
  await tester.pumpAndSettle();
  return app;
}

Future<void> _tapReachable(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Starts the timer at the default surface, then switches to [size] at 2x
/// text. For surfaces where the screens before the timer would need their
/// own scrolling, which isn't what these tests are about.
Future<AppHarness> startTimerThenResize(
  WidgetTester tester,
  Movie movie,
  Size size, {
  required Duration elapsed,
}) async {
  final app = await startTimer(tester, movie, elapsed: elapsed);
  useSurface(tester, size);
  await tester.pumpAndSettle();
  return app;
}

/// The space between the pinned header and the pinned controls. It scrolls
/// only when the ring at `AppTimerLayout.timerRingMin`, or the next scare's
/// details under it, don't fit.
final topBlock = find.descendant(
  of: find.byType(MovieTimerDial),
  matching: find.byType(Scrollable),
);

/// Everything on the timer fits: only the space between the pinned parts can
/// scroll at all, it has nothing to scroll to, and the ring is at least its
/// minimum.
void expectNothingScrolls(WidgetTester tester) {
  expect(
    find.descendant(
      of: find.byType(MovieTimerLayout),
      matching: find.byType(Scrollable),
    ),
    findsOneWidget,
  );
  expect(topBlockPosition(tester).maxScrollExtent, 0);
  expect(
    tester.getSize(find.byType(TimerRing)).shortestSide,
    greaterThanOrEqualTo(AppTimerLayout.timerRingMin),
  );
}

/// The whole ring and the pinned controls show without scrolling, even if the
/// details under the ring need a scroll.
void expectRingAndControlsShow(WidgetTester tester) {
  expect(tester.takeException(), isNull);
  expect(topBlockPosition(tester).pixels, 0);
  final ring = tester.getRect(find.byType(TimerRing));
  expect(tester.getRect(topBlock).intersect(ring), ring);
  expect(ring.shortestSide, greaterThanOrEqualTo(AppTimerLayout.timerRingMin));
  expect(bottomBlock, findsOneWidget);
  expectFullyOnScreen(tester, bottomBlock);
}

/// The timer's pinned bottom block: play/pause between the skip arrows.
final bottomBlock = find.byType(MovieTimerControls);

ScrollPosition topBlockPosition(WidgetTester tester) =>
    tester.state<ScrollableState>(topBlock).position;

/// Every widget [finder] matches is drawn fully inside the view.
void expectFullyOnScreen(WidgetTester tester, Finder finder) {
  final view = Offset.zero & tester.view.physicalSize;
  for (final element in finder.evaluate()) {
    final rect = tester.getRect(find.byElementPredicate((e) => e == element));
    expect(view.intersect(rect), rect, reason: '$rect is outside $view');
  }
}
