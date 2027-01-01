import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/platform_call_recorder.dart';
import '../app_harness.dart';
import '../press_look_probe.dart';
import 'shipped_switch_row.dart';

const _spots = ['title', 'switch', 'padding'];
const _scrollDistance = 60.0;

/// Short enough that every area scrolls, but too short to open one.
const _shortWindow = Size(360, 160);

/// Shrinks the window around the open area and scrolls [row] to its top.
Future<void> _makeScrollable(WidgetTester tester, ShippedSwitchRow row) async {
  tester.view.physicalSize = _shortWindow;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpAndSettle();
  await tester.ensureVisible(row.finder);
  await tester.pumpAndSettle();
}

Future<void> _expectUntouched(
  WidgetTester tester,
  AppHarness app,
  ShippedSwitchRow row,
) async {
  expect(row.value(tester), isFalse);
  expect(await row.savedValue(app), isFalse);
  expect(app.tapFeedback.tapCount, 0);
}

void main() {
  for (final row in ShippedSwitchRow.values) {
    for (final spot in _spots) {
      testWidgets('#470 AC-4: a tap on the $spot of ${row.title} flips it once '
          'and saves it', (tester) async {
        final app = await row.open(tester, stored: false);

        for (final expected in [true, false]) {
          await tester.tapAt(row.spots(tester)[spot]!);
          await tester.pumpAndSettle();

          expect(row.value(tester), expected);
          expect(await row.savedValue(app), expected);
        }
      });
    }

    testWidgets('#470 AC-5: five quick taps on ${row.title} flip it five '
        'times and save the last value', (tester) async {
      final app = await row.open(tester, stored: false);

      final shown = <bool>[];
      for (var tap = 0; tap < 5; tap++) {
        await tester.tap(find.text(row.title));
        await tester.pump();
        shown.add(row.value(tester));
      }
      await tester.pumpAndSettle();

      expect(shown, [true, false, true, false, true]);
      expect(row.value(tester), isTrue);
      expect(await row.savedValue(app), isTrue);
    });

    testWidgets('#470 AC-6: a press on ${row.title} that scrolls the screen '
        'flips nothing', (tester) async {
      final app = await row.open(tester, stored: false);
      await _makeScrollable(tester, row);
      final top = tester.getTopLeft(row.finder).dy;

      final press = await holdAt(
        tester,
        tester.getCenter(find.text(row.title)),
      );
      await press.moveBy(const Offset(0, kTouchSlop + 1));
      await press.moveBy(const Offset(0, _scrollDistance));
      await tester.pump();
      expect(tester.getTopLeft(row.finder).dy, isNot(top), reason: 'scrolled');
      await release(tester, press);

      await _expectUntouched(tester, app, row);
    });

    testWidgets('#470 AC-6: a press on ${row.title} released outside it flips '
        'nothing', (tester) async {
      final app = await row.open(tester, stored: false);

      final press = await holdAt(
        tester,
        tester.getCenter(find.text(row.title)),
      );
      await press.moveTo(
        tester.getBottomLeft(row.finder) + const Offset(0, _scrollDistance),
      );
      await release(tester, press);

      await _expectUntouched(tester, app, row);
    });

    testWidgets('#470 AC-7: holding ${row.title} is silent, and its release '
        '${row.confirmsTap ? 'confirms the tap once' : 'stays silent'}', (
      tester,
    ) async {
      final calls = PlatformCallRecorder.start(tester);
      final app = await row.open(tester, stored: false);
      void expectSilence() {
        expect(calls.sounds, 0);
        expect(calls.haptics, isEmpty);
        expect(app.hapticDevice.vibrations, 0);
      }

      final press = await holdAt(
        tester,
        tester.getCenter(find.text(row.title)),
      );
      expectSilence();
      expect(app.tapFeedback.tapCount, 0);

      await release(tester, press);
      expectSilence();
      expect(app.tapFeedback.tapCount, row.confirmsTap ? 1 : 0);
      expect(row.value(tester), isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }
}
