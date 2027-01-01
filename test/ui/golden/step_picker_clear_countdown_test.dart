import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/timer/scare_countdown_number.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../drawn_text.dart';
import '../fake_system_insets.dart';
import '../screens/compact_timer_harness.dart';
import '../screens/skip_arrows_harness.dart';
import '../screens/step_picker_harness.dart';
import '../timer_harness.dart';

const _smallPhone = Size(320, 568);
const _scare = Duration(hours: 10);

/// Each with how many lines it takes: a second one pushes the countdown down,
/// toward the picker.
const _titles = [('Jaws', 1), ('The Texas Chainsaw Massacre', 2)];

/// The small phone without bars, and with a status bar.
const _smallPhones = [
  (screen: _smallPhone, top: 0.0, bottom: 0.0),
  (screen: _smallPhone, top: 24.0, bottom: 0.0),
];

/// Starts a movie called [title], [left] before its only scare.
Future<AppHarness> _startBeforeScare(
  WidgetTester tester,
  ({Size screen, double top, double bottom}) phone, {
  required (String, int) title,
  required Duration left,
}) async {
  final (name, titleLines) = title;
  final app = await startSkippingAt(
    tester,
    _scare - left,
    movie: movieWithScaresAt(name, [_scare]),
  );
  fakeSystemInsets(tester, top: phone.top, homeIndicator: phone.bottom);
  await showOn(tester, phone.screen, textScale: 1);
  expect(lineCount(drawnTitle()), titleLines);
  return app;
}

/// The line the countdown's digits stand on, on the screen. Its text box
/// reaches below them.
double _countdownBaseline() {
  final number = drawnTextIn(find.byType(ScareCountdownNumber));
  final baseline = number.getDryBaseline(
    number.constraints,
    TextBaseline.alphabetic,
  )!;
  return number.localToGlobal(Offset(0, baseline)).dy;
}

void _expectClear(WidgetTester tester) => expect(
  tester.getRect(stepPicker).top,
  greaterThanOrEqualTo(_countdownBaseline()),
);

/// Opens each arrow's picker in turn and checks that it's [size] and clear of
/// the countdown, which reads [shown].
Future<void> _expectBothClear(
  WidgetTester tester,
  String shown, {
  Size size = compactPicker,
}) async {
  for (final (_, arrow) in skipArrows) {
    await holdArrow(tester, arrow);
    expect(find.text(shown), findsOneWidget);
    expect(tester.getSize(stepPicker), size);
    _expectClear(tester);
    await tester.tap(stepOption(5));
    await tester.pumpAndSettle();
  }
}

// Lives here for this folder's real fonts, which decide where the countdown's
// digits end.
void main() {
  for (final title in _titles) {
    for (final phone in _smallPhones) {
      for (final (id, left, shown) in [
        ('AC-1', const Duration(minutes: 7, seconds: 45), '07:45'),
        ('AC-2', const Duration(minutes: 12, seconds: 34), '12:34'),
        ('AC-2', const Duration(minutes: 59, seconds: 59), '59:59'),
        ('AC-3', const Duration(hours: 1), '1:00:00'),
        ('AC-3', const Duration(hours: 9, minutes: 59, seconds: 59), '9:59:59'),
      ]) {
        testWidgets('#517 $id: both pickers are clear of $shown under '
            '"${title.$1}" on $phone', (tester) async {
          await _startBeforeScare(tester, phone, title: title, left: left);

          await _expectBothClear(tester, shown);
        });
      }
    }

    for (final (id, phone, size) in const [
      ('AC-4', (screen: Size(360, 640), top: 24.0, bottom: 0.0), compactPicker),
      ('AC-4', (screen: Size(375, 667), top: 24.0, bottom: 0.0), compactPicker),
      (
        'AC-4',
        (screen: Size(360, 640), top: 24.0, bottom: 48.0),
        compactPicker,
      ),
      ('AC-5', (screen: Size(360, 704), top: 24.0, bottom: 0.0), regularPicker),
      ('AC-5', (screen: Size(430, 704), top: 24.0, bottom: 0.0), regularPicker),
    ]) {
      testWidgets('#517 $id: both pickers are $size and clear of the countdown '
          'under "${title.$1}" on $phone', (tester) async {
        await _startBeforeScare(
          tester,
          phone,
          title: title,
          left: const Duration(minutes: 12, seconds: 34),
        );

        await _expectBothClear(tester, '12:34', size: size);
      });
    }

    testWidgets('#517 AC-7: both pickers are clear under "${title.$1}" while '
        'paused and on "Jump scare now"', (tester) async {
      final app = await _startBeforeScare(
        tester,
        _smallPhones.first,
        title: title,
        left: const Duration(minutes: 12, seconds: 34),
      );
      await tapPlaybackControl(tester);
      expect(find.text(PlaybackPhaseLabel.paused), findsOneWidget);
      await _expectBothClear(tester, '12:34');

      await tapPlaybackControl(tester);
      await tickTo(tester, app, _scare - seconds(5));
      expect(find.text(PlaybackPhaseLabel.imminent), findsOneWidget);
      await _expectBothClear(tester, '00:05');
    });
  }

  for (final (name, arrow) in skipArrows) {
    testWidgets('#517 AC-6: the open $name picker stays clear when the digits '
        'grow under an hour', (tester) async {
      const justOverAnHour = Duration(hours: 1, seconds: 1);
      final app = await _startBeforeScare(
        tester,
        _smallPhones.last,
        title: _titles.last,
        left: justOverAnHour,
      );
      await holdArrow(tester, arrow);
      expect(find.text('1:00:01'), findsOneWidget);
      _expectClear(tester);

      await tickTo(tester, app, app.clock.elapsed + seconds(2));

      expect(find.text('59:59'), findsOneWidget);
      _expectClear(tester);
    });
  }
}
