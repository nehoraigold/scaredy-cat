import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/back_skip_preference.dart';
import 'package:scaredy_cat/application/playback/forward_skip_preference.dart';
import 'package:scaredy_cat/ui/components/playback/skip_arrow.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

import '../app_harness.dart';
import '../components/skip_button_finders.dart';
import '../record_platform_messages.dart';
import 'step_picker_harness.dart';

/// The picker's options, from top to bottom.
const stepsInOrder = [30, 15, 5];

/// How the amounts that aren't the standard one are saved, by seconds.
const savedStepNames = {15: 'fifteenSeconds', 30: 'thirtySeconds'};

/// Each arrow with where its amount is saved, which way it moves the timer and
/// what screen readers call it.
final savedArrows = [
  (skipBack, BackSkipPreference.key, -1, 'Back'),
  (skipForward, ForwardSkipPreference.key, 1, 'Forward'),
];

/// A place on the open picker, beside its options.
Offset capsulePadding(WidgetTester tester) =>
    tester.getRect(stepPicker).centerLeft + const Offset(AppSpacing.xs / 2, 0);

/// A place just outside the open picker, where a marked option reaches.
Offset besideCapsule(WidgetTester tester) =>
    tester.getRect(stepPicker).centerLeft - const Offset(2, 0);

/// Holds [arrow] until its picker has opened, and keeps the finger down.
Future<TestGesture> holdOpen(WidgetTester tester, Finder arrow) async {
  final finger = await tester.press(arrow, warnIfMissed: false);
  await tester.pump(kLongPressTimeout);
  await tester.pumpAndSettle();
  return finger;
}

extension SlidingFinger on TestGesture {
  /// Moves onto the middle of the open picker's option for [seconds].
  Future<void> slideTo(WidgetTester tester, int seconds) =>
      slideToPlace(tester, tester.getCenter(stepOption(seconds)));

  Future<void> slideToPlace(WidgetTester tester, Offset place) async {
    await moveTo(place);
    await tester.pumpAndSettle();
  }

  Future<void> lift(WidgetTester tester) async {
    await up();
    await tester.pumpAndSettle();
  }
}

/// How many times its normal size the arrow and number of the option for
/// [seconds] are drawn.
double drawnScale(WidgetTester tester, int seconds) {
  final arrow = find.descendant(
    of: stepOption(seconds),
    matching: find.byType(SkipArrow),
  );
  return tester.getRect(arrow).width / tester.getSize(arrow).width;
}

/// Checks that only the option for [seconds] is drawn as marked, or none when
/// it's null.
void expectMarked(WidgetTester tester, int? seconds) {
  for (final step in stepsInOrder) {
    expect(
      drawnScale(tester, step),
      closeTo(step == seconds ? AppTimerLayout.skipOptionGrowth : 1, 1e-6),
      reason: '$step',
    );
  }
}

/// Starts watching [app]'s timer, whose arrows have nothing saved, and returns
/// a check that nothing has been picked, moved or announced since.
VoidCallback watchForPicks(WidgetTester tester, AppHarness app) {
  final before = timerState(tester, app);
  final expectNoneSaved = watchForSaves(tester, app);
  return () {
    expect(timerState(tester, app), before);
    expectNoneSaved();
  };
}

/// Like [watchForPicks], for when the arrows are gone by the time of the check.
VoidCallback watchForSaves(WidgetTester tester, AppHarness app) {
  final announced = recordAnnouncements(tester);
  return () {
    expect(tester.takeException(), isNull);
    expect(announced, isEmpty);
    for (final key in [BackSkipPreference.key, ForwardSkipPreference.key]) {
      expect(app.preferenceStore.containsKey(key), isFalse, reason: key);
    }
  };
}
