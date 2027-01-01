import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'tab_slide_harness.dart';
import 'tab_swipe_harness.dart';

/// An end of the tab pages.
enum TabEnd {
  movies('Movies', outward: 1),
  settings('Settings', outward: -1);

  const TabEnd(this.tab, {required this.outward});

  final String tab;

  /// The sign of a drag past this end, in left-to-right text: + is right.
  final double outward;

  TabEnd get other => this == movies ? settings : movies;
}

const pullLimit = AppMotion.slideOffset;

/// How far the content gives for a finger [distance] dp past an end: the
/// design's formula, written out here so the tests don't trust the app's.
double pullFor(double distance) =>
    pullLimit * distance / (distance + pullLimit);

/// How far past an end a finger is when the content has given by [pull].
double fingerPastEnd(double pull) => pullLimit * pull / (pullLimit - pull);

/// Equal to a hundredth of a dp, as the design gives the offsets.
Matcher isOffset(double offset) => moreOrLessEquals(offset, epsilon: 0.005);

/// Pumps the whole app and lets it settle on [end]'s tab.
Future<void> pumpAtEnd(WidgetTester tester, TabEnd end) async {
  await pumpSwipeApp(tester);
  await goToEnd(tester, end);
}

/// Goes from Movies to [end]'s tab and waits out the slide.
Future<void> goToEnd(WidgetTester tester, TabEnd end) async {
  if (end == TabEnd.movies) return;
  await slideFor(tester, end.tab, AppMotion.move);
  await tester.pump();
}

/// Moves a finger already on the pages sideways by [dx] dp, without speed.
Future<void> dragDp(WidgetTester tester, TestGesture finger, double dx) async {
  await finger.moveBy(Offset(dx, 0));
  await tester.pump();
}

/// Puts a finger on the pages and drags it [distance] dp past [end].
Future<TestGesture> holdPull(
  WidgetTester tester,
  TabEnd end, {
  double distance = 200,
}) async {
  final finger = await tester.startGesture(tester.getCenter(swipePages));
  await dragDp(tester, finger, end.outward * distance);
  return finger;
}

/// Pulls 200 dp past [end], lets go and stops [elapsed] into the return.
Future<void> releasePull(
  WidgetTester tester,
  TabEnd end,
  Duration elapsed,
) async {
  await (await holdPull(tester, end)).up();
  await tester.pump();
  await tester.pump(elapsed);
}

/// How far [end]'s content is from rest, in dp: + is past the end.
double pullAt(WidgetTester tester, TabEnd end) =>
    end.outward * screenLeft(tester, end.tab);

/// Waits out a return frame by frame and gives the pull in each frame, from
/// the one the finger left.
Future<List<double>> sampleReturn(WidgetTester tester, TabEnd end) async {
  final pulls = [pullAt(tester, end)];
  await tester.pump();
  for (var time = Duration.zero; time < AppMotion.move; time += ms(10)) {
    await tester.pump(ms(10));
    pulls.add(pullAt(tester, end));
  }
  return pulls;
}

/// The content only ever came closer to rest, and never went through it.
void expectOnlyShrinks(List<double> pulls) {
  for (final (index, pull) in pulls.skip(1).indexed) {
    expect(pull, inInclusiveRange(0, pulls[index]), reason: 'frame $index');
  }
  expect(pulls.last, 0);
}
