import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/components/timer_ring.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_controls.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_dial.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../app_harness.dart';

const phone = Size(360, 640);
const shortPhone = Size(360, 480);
const landscapePhone = Size(640, 360);

/// Makes the test view [size] with text scaled by [textScale], and undoes it
/// after the test.
void useSurface(WidgetTester tester, Size size, {double textScale = 2}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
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

/// The space between the pinned header and the pinned controls, which
/// scrolls only when the ring would be smaller than `AppSizes.timerRingMin`.
final topBlock = find.descendant(
  of: find.byType(MovieTimerDial),
  matching: find.byType(Scrollable),
);

/// The ring is at least its minimum, so nothing on the timer scrolls.
void expectNothingScrolls(WidgetTester tester) {
  expect(
    find.descendant(
      of: find.byType(MovieTimerLayout),
      matching: find.byType(Scrollable),
    ),
    findsNothing,
  );
  expect(
    tester.getSize(find.byType(TimerRing)).shortestSide,
    greaterThanOrEqualTo(AppSizes.timerRingMin),
  );
}

/// The timer's pinned bottom block: the adjust row and play/pause.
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
