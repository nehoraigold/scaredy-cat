import 'dart:math';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/components/timer/dragged_time_readout.dart';
import 'package:scaredy_cat/ui/components/timer/ring_geometry.dart';
import 'package:scaredy_cat/ui/components/timer/timer_ring.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/movie_timer_layout.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/long_movies.dart';
import '../app_harness.dart';
import '../settings/general_harness.dart' show storeSpoilerFree;
import '../timer_harness.dart';
import 'end_movie_harness.dart' show selectionOf;
import 'movie_timer_harness.dart';
import 'ring_steps_harness.dart';
import 'timer_ring_harness.dart';

const halfTarget = 32.0;

/// A finger that holds the dot, or tried to. It goes round the ring at the
/// distance from its center where it pressed.
class DotFinger {
  DotFinger._(this._tester, this.gesture, this._center, this._finger);

  /// Presses [offset] from the dot's center.
  static Future<DotFinger> press(
    WidgetTester tester, {
    Offset offset = Offset.zero,
  }) async {
    final center = tester.getCenter(find.byType(TimerRing));
    final at = dotCenter(tester) + offset;
    final gesture = await tester.startGesture(at);
    return DotFinger._(tester, gesture, center, at - center);
  }

  /// Presses and keeps still until the dot is grabbed, and its halo is in.
  static Future<DotFinger> hold(
    WidgetTester tester, {
    Offset offset = Offset.zero,
  }) async {
    final finger = await press(tester, offset: offset);
    await tester.pump(AppMotion.dotHold);
    await tester.pumpAndSettle();
    return finger;
  }

  final WidgetTester _tester;
  final TestGesture gesture;
  final Offset _center;

  /// Relative to [_center].
  Offset _finger;

  /// Goes round by [turns], in small moves as a real finger does.
  Future<void> turn(double turns) async {
    final moves = max(1, (turns.abs() * 36).ceil());
    final angle = 2 * pi * turns / moves;
    for (var move = 0; move < moves; move++) {
      _finger = Offset(
        _finger.dx * cos(angle) - _finger.dy * sin(angle),
        _finger.dx * sin(angle) + _finger.dy * cos(angle),
      );
      await gesture.moveTo(_center + _finger);
    }
    await _tester.pumpAndSettle();
  }

  /// Moves straight to [distance] from the ring's center.
  Future<void> goTo({required double distance}) async {
    _finger = _finger / _finger.distance * distance;
    await gesture.moveTo(_center + _finger);
    await _tester.pumpAndSettle();
  }

  Future<void> release() async {
    await gesture.up();
    await _tester.pumpAndSettle();
  }

  Future<void> cancel() async {
    await gesture.cancel();
    await _tester.pumpAndSettle();
  }
}

/// The point at [position] on the ring, 0 to 1 clockwise from the top.
Offset pointOnRing(WidgetTester tester, double position) =>
    RingGeometry.pointOn(
      RingGeometry.timer.circleIn(tester.getRect(find.byType(TimerRing))),
      position,
    );

Offset dotCenter(WidgetTester tester) =>
    pointOnRing(tester, ringPainter(tester).progress);

/// The time the dot stands at on `longMovie`'s ring, or another as long.
Duration timerPositionOf(WidgetTester tester) => Duration(
  seconds: (ringPainter(tester).progress * minutes(100).inSeconds).round(),
);

final heldReadout = find.byType(DraggedTimeReadout);

bool isHeld(WidgetTester tester) => timerPlayback(tester).isHeld;

/// Every text under [part], as one string each, in reading order.
List<String> textsIn(Finder part) => [
  for (final element
      in find.descendant(of: part, matching: find.byType(RichText)).evaluate())
    (element.widget as RichText).text.toPlainText(),
];

/// Checks that the dot is held and the ring reads exactly [lines].
void expectHeld(WidgetTester tester, List<String> lines) {
  expect(isHeld(tester), isTrue);
  expect(textsIn(heldReadout), lines);
  expect(ringPainter(tester).haloOpacity, 1);
}

/// Checks that the timer looks and works as if the dot was never held.
void expectNotHeld(WidgetTester tester) {
  expect(isHeld(tester), isFalse);
  expect(heldReadout, findsNothing);
  expect(ringPainter(tester).haloOpacity, 0);
}

/// [startAt] on a phone, at 1x text.
Future<AppHarness> startOnPhone(
  WidgetTester tester,
  Duration position, {
  Movie? movie,
  Size size = phone,
  bool isPaused = false,
  bool spoilerFree = false,
  bool majorOnly = false,
}) async {
  final app = await startAt(
    tester,
    position,
    movie: movie,
    spoilerFree: spoilerFree,
    majorOnly: majorOnly,
  );
  useSurface(tester, size, textScale: 1);
  await tester.pumpAndSettle();
  if (isPaused) await tapPlaybackControl(tester);
  app.tapFeedback.reset();
  return app;
}

/// Plays a movie with no jump scares to [position] and opens its timer. Its
/// own screen doesn't offer to watch it, so this starts it from outside.
Future<AppHarness> startScareless(
  WidgetTester tester,
  Movie movie,
  Duration position, {
  bool spoilerFree = false,
}) async {
  final app = AppHarness([movie]);
  await storeSpoilerFree(app, value: spoilerFree);
  await app.pump(tester);
  selectionOf(tester).select(movie);
  timerPlayback(tester).start();
  await tester.pumpAndSettle();
  await app.openMovie(tester, movie.title);
  useSurface(tester, phone, textScale: 1);
  await tickTo(tester, app, position);
  return app;
}

List<Duration> warnedTimes(AppHarness app) => [
  for (final scare in app.alert.warned) scare.time,
];

/// Leaves the app, or only opens the app switcher, and comes back.
void leaveApp(AppHarness app) {
  for (final appUse in app.createdAppUses) {
    appUse.leave();
  }
}

void comeBackToApp(AppHarness app) {
  for (final appUse in app.createdAppUses) {
    appUse.comeBack();
  }
}

/// Everything the timer shows as text.
List<String> timerTexts() => textsIn(find.byType(MovieTimerLayout));

/// Every node screen readers can reach.
List<SemanticsNode> semanticsNodes() =>
    find.semantics.byPredicate((_) => true).evaluate().toList();

/// Everything screen readers can hear.
List<String> spokenTexts() => [
  for (final node in semanticsNodes())
    for (final text in [
      node.label,
      node.value,
      node.increasedValue,
      node.decreasedValue,
      node.hint,
    ])
      if (text.isNotEmpty) text,
];
