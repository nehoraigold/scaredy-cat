import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/long_movies.dart';
import '../app_harness.dart';
import '../components/skip_button_finders.dart';
import '../find_back_button.dart';
import '../record_platform_messages.dart';
import 'dot_drag_harness.dart';
import 'end_movie_harness.dart';
import 'movie_timer_harness.dart';
import 'timer_ring_harness.dart' show ringPainter, timerPlayback;

final _timer = find.byType(MovieTimerLayout);
final _ring = find.semantics.byLabel(TimerRing.semanticsLabel);

/// Where a second finger could land, by name.
Map<String, Offset> _otherPlaces(WidgetTester tester) => {
  'the back arrow': tester.getCenter(skipBack),
  'the forward arrow': tester.getCenter(skipForward),
  'pause': tester.getCenter(find.byType(PlaybackControl)),
  'the menu': tester.getCenter(endMenu),
  'Back': tester.getCenter(screenBackButton),
  'the ring': pointOnRing(tester, 0.5),
  'the dot': dotCenter(tester) + const Offset(10, 0),
};

/// Checks that the grab goes on as if no other finger had touched anything.
void _expectOnlyTheGrab(WidgetTester tester, AppHarness app, String place) {
  expectHeld(tester, ['Elapsed', '0:25:00', 'Next scare in 05:00']);
  expect(app.tapFeedback.tapCount, 1, reason: '$place: only the grab');
  expect(app.clock.elapsed, minutes(25), reason: place);
  expect(timerPlayback(tester).isPlaying, isTrue, reason: place);
  expect(isMenuOpen(tester), isFalse, reason: place);
  expect(_timer, findsOneWidget, reason: place);
}

List<SemanticsNode> _liveRegions() => [
  for (final node in semanticsNodes())
    if (node.flagsCollection.isLiveRegion) node,
];

bool _offers(SemanticsNode node, SemanticsAction action) =>
    node.getSemanticsData().hasAction(action);

void main() {
  testWidgets(
    '#404 AC-26, #505 AC-21: while held, a second finger does nothing anywhere',
    (tester) async {
      final app = await startOnPhone(tester, minutes(25));
      final finger = await DotFinger.hold(tester);

      for (final MapEntry(key: place, value: at) in _otherPlaces(
        tester,
      ).entries) {
        await tester.tapAt(at);
        await tester.pumpAndSettle();
        _expectOnlyTheGrab(tester, app, place);
      }

      await finger.turn(0.1);
      await finger.release();
      expect(app.clock.elapsed, minutes(35));

      await skipBy(tester, 5);
      await skipBy(tester, -10);
      expect(app.clock.elapsed, minutes(34, 55));
    },
  );

  testWidgets(
    '#404 AC-27, #505 AC-21: a second finger already down before the grab does '
    'nothing when it lifts',
    (tester) async {
      final app = await startOnPhone(tester, minutes(25));

      for (final MapEntry(key: place, value: at) in _otherPlaces(
        tester,
      ).entries) {
        if (place == 'the dot') continue;
        app.tapFeedback.reset();
        final other = await tester.startGesture(at);
        final finger = await DotFinger.hold(tester);
        await other.up();
        await tester.pumpAndSettle();

        _expectOnlyTheGrab(tester, app, place);
        await finger.cancel();
      }
    },
  );

  // Flutter gives every finger on a dial that scrolls to its scroll view once
  // one of them is, so the ring never moves under a held finger.
  testWidgets('#404 AC-27: on a dial that scrolls, a second finger on it '
      'before the grab prevents the grab', (tester) async {
    await startOnPhone(tester, minutes(2));
    useSurface(tester, const Size(320, 400));
    await tester.pumpAndSettle();
    final scroll = topBlockPosition(tester);
    expect(scroll.maxScrollExtent, greaterThan(40));

    final alone = await DotFinger.hold(tester);
    expect(isHeld(tester), isTrue);
    await alone.cancel();

    final pressing = await DotFinger.press(tester);
    final later = await tester.startGesture(tester.getCenter(topBlock));
    await tester.pump(AppMotion.dotHold);
    expectNotHeld(tester);
    await pressing.release();
    await later.up();

    final scrolling = await tester.startGesture(tester.getCenter(topBlock));
    await scrolling.moveBy(const Offset(0, -30));
    await tester.pump();
    final late = await DotFinger.hold(tester);
    expectNotHeld(tester);
    await late.release();
    await scrolling.up();
  });

  testWidgets(
    '#404 AC-28: near the left edge a hold drags, and only a quick swipe goes '
    'back',
    (tester) async {
      final app = await startOnPhone(tester, minutes(75));
      const nearEdge = Offset(-25, 0);
      final finger = await DotFinger.hold(tester, offset: nearEdge);
      expect(isHeld(tester), isTrue);

      await finger.gesture.moveBy(const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(isHeld(tester), isTrue);
      await tester.dragFrom(const Offset(5, 300), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(isHeld(tester), isTrue);
      expect(tester.getTopLeft(_timer).dx, 0);
      await finger.cancel();
      expect(app.clock.elapsed, minutes(75));

      await tester.dragFrom(dotCenter(tester) + nearEdge, const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(_timer, findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('#404 AC-29: with the End movie menu open, a hold only closes '
      'the menu', (tester) async {
    final app = await startOnPhone(tester, minutes(25));
    await openEndMenu(tester);
    final closing = await DotFinger.hold(tester);
    expectNotHeld(tester);
    expect(isMenuOpen(tester), isFalse);
    expect(app.tapFeedback.tapCount, 0);
    await closing.release();

    final finger = await DotFinger.hold(tester);
    expect(isHeld(tester), isTrue);
    await finger.release();
  });

  testWidgets('#404 AC-30: while held nothing is announced or live, and screen '
      'readers can do nothing', (tester) async {
    final app = await startOnPhone(tester, minutes(25));
    final announced = recordAnnouncements(tester);
    expect(_liveRegions(), hasLength(1));
    expect(
      _offers(_ring.evaluate().single, SemanticsAction.longPress),
      isFalse,
    );

    final finger = await DotFinger.hold(tester);
    await finger.turn(0.3);
    expect(announced, isEmpty);
    expect(_liveRegions(), isEmpty);
    for (final action in [
      SemanticsAction.tap,
      SemanticsAction.longPress,
      SemanticsAction.increase,
      SemanticsAction.decrease,
    ]) {
      expect(
        semanticsNodes().where((node) => _offers(node, action)),
        isEmpty,
        reason: '$action',
      );
    }
    await finger.release();

    tester.semantics.increase(_ring);
    await tester.pumpAndSettle();
    expect(app.clock.elapsed, minutes(60));
    expect(announced, ['Moved to 1:00:00']);
    expect(ringPainter(tester).progress, 0.6);
  });
}
