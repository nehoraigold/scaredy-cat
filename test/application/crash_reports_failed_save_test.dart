import 'package:flutter_test/flutter_test.dart';

import 'gated_crash_reports_run.dart';

const _failureOrders = [
  [0, 1],
  [1, 0],
];

void main() {
  late GatedCrashReportsRun run;

  setUp(() => run = GatedCrashReportsRun());

  for (final readEndsFirst in [true, false]) {
    final order = readEndsFirst ? 'the read ends first' : 'the save ends first';

    test('#557 AC-3: with off saved, a tap to off that fails to save stays '
        'off and sends nothing when $order', () async {
      await run.failAt('Before tap');
      run.tap(on: false);

      readEndsFirst ? await run.endRead(stored: false) : await run.failTap(0);
      expect(run.isOn, isFalse);
      await run.failAt('Between');
      readEndsFirst ? await run.failTap(0) : await run.endRead(stored: false);
      await run.failAt('After');
      await run.handOverCrashes();

      expect(run.isOn, isFalse);
      expect(run.sent, isEmpty);
    });

    test('#557 AC-5: after a failed read and a failed save it is off until a '
        'tap to on saves, when $order', () async {
      await run.failAt('Before tap');
      run.tap(on: false);

      readEndsFirst ? await run.failRead() : await run.failTap(0);
      expect(run.isOn, isFalse);
      await run.failAt('Between');
      readEndsFirst ? await run.failTap(0) : await run.failRead();
      await run.failAt('After');
      await run.handOverCrashes();
      expect(run.isOn, isFalse);
      expect(run.sent, isEmpty);

      run.tap(on: true);
      await run.saveTap(1);
      await run.failAt('Turned on');

      expect(run.isOn, isTrue);
      expect(run.sent, ['Turned on error']);
    });
  }

  for (final stored in [true, null]) {
    test('#557 AC-4: with $stored saved, a tap to off that fails after the '
        'read turns back on, and only later failures are sent', () async {
      await run.failAt('Before tap');
      run.tap(on: false);

      await run.endRead(stored: stored);
      expect(run.isOn, isFalse);
      await run.failAt('Between');
      await run.failTap(0);
      expect(run.isOn, isTrue);
      await run.failAt('After');
      await run.handOverCrashes();

      expect(run.sent, ['After error', 'After crash']);
    });
  }

  for (final order in _failureOrders) {
    test('#557 AC-6: with off saved and read, taps on then off that fail in '
        'the order $order end off', () async {
      await run.endRead(stored: false);
      run.tap(on: true);
      run.tap(on: false);

      for (final tap in order) {
        await run.failTap(tap);
      }
      await run.failAt('After');

      expect(run.isOn, isFalse);
      expect(run.sent, isEmpty);
    });

    for (final stored in [false, true]) {
      test('#557 AC-7: taps off then on that fail in the order $order count '
          'as off until the read, then as $stored', () async {
        run.tap(on: false);
        run.tap(on: true);

        for (final tap in order) {
          await run.failTap(tap);
        }
        expect(run.isOn, isFalse);
        await run.failAt('While unknown');
        await run.endRead(stored: stored);

        expect(run.isOn, stored);
        expect(run.sent, isEmpty);
      });
    }
  }
}
