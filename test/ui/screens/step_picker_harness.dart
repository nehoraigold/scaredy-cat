import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/back_skip_preference.dart';
import 'package:scaredy_cat/application/playback/forward_skip_preference.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/domain/playback/skip_amount.dart';
import 'package:scaredy_cat/ui/components/playback/step_picker.dart';
import 'package:scaredy_cat/ui/components/playback/step_picker_option.dart';

import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/scare_at.dart';
import '../../fakes/watched_key_preference_store.dart';
import '../app_harness.dart';
import '../components/skip_button_finders.dart';
import '../timer_harness.dart';
import '../watch_movie.dart';
import 'skip_arrows_harness.dart';

final stepPicker = find.byType(StepPicker);

/// How big the whole picker is on a short screen, and on any other.
const compactPicker = Size(56, 152);
const regularPicker = Size(72, 200);

/// Each arrow with its name, as `(name, arrow)`.
final skipArrows = [('back', skipBack), ('forward', skipForward)];

SkipAmount _amountOf(int seconds) => SkipAmount.values.firstWhere(
  (amount) => amount.duration.inSeconds == seconds,
);

/// The open picker's option for [seconds].
Finder stepOption(int seconds) => find.descendant(
  of: stepPicker,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is StepPickerOption &&
        widget.offset.abs() == _amountOf(seconds).duration,
  ),
);

/// Holds [arrow] until its long press, lifts the finger and settles.
Future<void> holdArrow(WidgetTester tester, Finder arrow) async {
  final finger = await tester.press(arrow, warnIfMissed: false);
  await tester.pump(kLongPressTimeout);
  await finger.up();
  await tester.pumpAndSettle();
}

/// Sets [arrow] to [seconds] through its picker.
Future<void> pickStep(WidgetTester tester, Finder arrow, int seconds) async {
  await holdArrow(tester, arrow);
  await tester.tap(stepOption(seconds));
  await tester.pumpAndSettle();
}

/// The numbers drawn in the back and the forward arrow.
List<String> skipNumbers(WidgetTester tester) => [
  for (final (_, arrow) in skipArrows)
    tester
        .widget<Text>(find.descendant(of: arrow, matching: find.byType(Text)))
        .data!,
];

/// The seconds of the option drawn as selected, and none other.
int selectedStep(WidgetTester tester) => tester
    .widgetList<StepPickerOption>(
      find.descendant(of: stepPicker, matching: find.byType(StepPickerOption)),
    )
    .where((option) => option.isSelected)
    .single
    .offset
    .inSeconds
    .abs();

/// Saves the arrows' amounts in [app]'s store, as an earlier run would have.
Future<void> storeSteps(AppHarness app, {int? back, int? forward}) async {
  final store = app.preferenceStore;
  if (back != null) {
    await store.writeString(
      BackSkipPreference.key,
      value: _amountOf(back).name,
    );
  }
  if (forward != null) {
    await store.writeString(
      ForwardSkipPreference.key,
      value: _amountOf(forward).name,
    );
  }
}

/// The timer at 1:30 with both arrows set to [current] seconds, over a store
/// that records what's saved from then on for the arrow with [key].
Future<(AppHarness, WatchedKeyPreferenceStore)> startWatchingSaves(
  WidgetTester tester, {
  String key = BackSkipPreference.key,
  int current = 5,
}) async {
  final store = WatchedKeyPreferenceStore(key);
  final app = await startWithSteps(
    tester,
    seconds(90),
    back: current,
    forward: current,
    preferenceStore: store,
  );
  store.calls.clear();
  return (app, store);
}

/// [startSkippingAt] with the arrows set to [back] and [forward] seconds.
Future<AppHarness> startWithSteps(
  WidgetTester tester,
  Duration position, {
  int back = 5,
  int forward = 5,
  Movie? movie,
  InMemoryPreferenceStore? preferenceStore,
}) async {
  final shown = movie ?? withRuntime;
  final app = AppHarness([shown], preferenceStore: preferenceStore);
  await storeSteps(app, back: back, forward: forward);
  await app.pump(tester);
  await app.openMovie(tester, shown.title);
  await watchMovie(tester);
  await tickTo(tester, app, position);
  app.tapFeedback.reset();
  return app;
}

/// What must stay the same while a picker opens and closes: the time, playing
/// or paused, and both arrows' numbers.
List<Object> timerState(WidgetTester tester, AppHarness app) => [
  app.clock.elapsed,
  app.clock.isRunning,
  skipNumbers(tester),
];

/// Checks that one picker is open, centered on [arrow] and just above it.
void expectOpenOver(WidgetTester tester, Finder arrow) {
  final picker = tester.getRect(stepPicker);
  final target = tester.getRect(arrow);
  expect(picker.center.dx, closeTo(target.center.dx, 0.01));
  expect(target.top - picker.bottom, 8);
}
