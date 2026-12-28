import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/reduce_motion_settings.dart';
import 'display_motion_harness.dart';

final _halfMove = AppMotion.move ~/ 2;

// Pumps the bare row through the real ReduceMotionOverride, with [stored]
// already loaded.
Future<void> _pumpLoaded(WidgetTester tester, {bool? stored}) async {
  final store = InMemoryPreferenceStore();
  if (stored != null) {
    await store.writeBool('reduce_motion', value: stored);
  }
  await pumpBareRow(tester, store);
  await tester.pumpAndSettle();
}

/// Taps [label] and pumps the one frame that starts the move.
Future<void> _startMoveTo(WidgetTester tester, String label) async {
  await tester.tap(reduceMotionOption(label));
  await tester.pump();
}

bool _isBetween(double value, double a, double b) =>
    value > (a < b ? a : b) && value < (a < b ? b : a);

void _expectSliding(WidgetTester tester, String from, String to) {
  expect(
    _isBetween(
      pillRect(tester).center.dx,
      optionRect(tester, from).center.dx,
      optionRect(tester, to).center.dx,
    ),
    isTrue,
    reason: 'the pill is between $from and $to mid-move',
  );
}

void _expectAt(WidgetTester tester, String label) =>
    expect(pillRect(tester), optionRect(tester, label));

void main() {
  testWidgets('AC-12: Off to On slides over the move duration', (tester) async {
    await _pumpLoaded(tester, stored: false);

    await _startMoveTo(tester, onOption);
    await tester.pump(_halfMove);
    _expectSliding(tester, offOption, onOption);
    await tester.pump(AppMotion.move - _halfMove);

    _expectAt(tester, onOption);
  });

  testWidgets('AC-13: On to Off cuts to Off in one frame', (tester) async {
    await _pumpLoaded(tester, stored: true);

    await _startMoveTo(tester, offOption);

    _expectAt(tester, offOption);
  });

  testWidgets('AC-14: with the phone on, Auto to On cuts', (tester) async {
    useReduceMotionSetting(tester, reduceMotionSettings.values.first);
    await _pumpLoaded(tester);

    await _startMoveTo(tester, onOption);

    _expectAt(tester, onOption);
  });

  testWidgets('AC-14: with the phone off, Auto to Off slides', (tester) async {
    await _pumpLoaded(tester);

    await _startMoveTo(tester, offOption);
    await tester.pump(_halfMove);

    _expectSliding(tester, autoOption, offOption);
  });

  testWidgets('AC-15: a started slide is not cut short when the new value '
      'arrives, and the next tap moves under the value now in force', (
    tester,
  ) async {
    await _pumpLoaded(tester, stored: false);

    await _startMoveTo(tester, onOption);
    expect(preferenceOf(tester).choice, isTrue);
    await tester.pump(const Duration(milliseconds: 1));
    final early = pillRect(tester).center.dx;
    await tester.pump(_halfMove);
    _expectSliding(tester, offOption, onOption);
    expect(pillRect(tester).center.dx, isNot(early));

    await _startMoveTo(tester, autoOption);

    _expectAt(tester, autoOption);
  });
}
