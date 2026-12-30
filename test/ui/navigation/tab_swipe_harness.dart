import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/navigation/swipeable_tab_pages.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import 'tab_motion_harness.dart';
import 'tab_state_harness.dart';

final swipePages = find.byType(SwipeableTabPages);

/// Pumps the whole app over [movies] and lets it settle on Movies.
Future<AppHarness> pumpSwipeApp(
  WidgetTester tester, [
  List<Movie>? movies,
]) async {
  final app = AppHarness(movies ?? SampleMovies.two);
  await app.pump(tester);
  await tester.pumpAndSettle();
  return app;
}

double pageWidth(WidgetTester tester) => tester.getSize(swipePages).width;

/// Where [tab]'s screen starts, from the left edge of the pages.
double screenLeft(WidgetTester tester, String tab) =>
    tester.getTopLeft(screenOf(tab)).dx - tester.getTopLeft(swipePages).dx;

/// Drags across the pages by [fraction] of their width (negative is to the
/// left) too slowly to count as a fling, lets go and waits for the settle.
Future<void> slowSwipe(WidgetTester tester, double fraction) async {
  await tester.timedDrag(
    swipePages,
    Offset(fraction * pageWidth(tester), 0),
    const Duration(seconds: 2),
  );
  await tester.pumpAndSettle();
}

/// Flings the pages a short [dx] at [speed] dp/s and waits for the settle.
Future<void> flingPages(WidgetTester tester, double dx, double speed) async {
  await tester.fling(swipePages, Offset(dx, 0), speed);
  await tester.pumpAndSettle();
}

/// Puts a finger on the pages and moves it sideways by [fraction] of their
/// width, in steps, without letting go.
Future<TestGesture> holdSwipe(WidgetTester tester, double fraction) async {
  final gesture = await tester.startGesture(tester.getCenter(swipePages));
  final dx = fraction * pageWidth(tester);
  for (var step = 0; step < 4; step++) {
    await gesture.moveBy(Offset(dx / 4, 0));
    await tester.pump();
  }
  return gesture;
}

/// The tabs whose screen is laid out and painted, in bar order.
List<String> shownTabs() => [
  for (final tab in tabScreens.keys)
    if (isShown(tab)) tab,
];

/// At rest: the selected tab is the one page shown, at the left edge, with
/// the pill on its cell.
void expectAtRestOn(WidgetTester tester, String tab) {
  final label = tabScreens.keys.toList();
  expect(selectedTab(tester), label.indexOf(tab), reason: 'selected tab');
  expect(shownTabs(), [tab], reason: 'shown pages');
  expect(screenLeft(tester, tab), 0, reason: 'page in place');
  expect(pillRect(tester), cellRect(tester, tab), reason: 'pill');
}
