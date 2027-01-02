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

/// Pumps the rest of a move that [_startMoveTo] started, checking that it is
/// between [from] and [to] halfway and at [to] after the move duration.
Future<void> _expectSlide(WidgetTester tester, String from, String to) async {
  await tester.pump(_halfMove);
  _expectSliding(tester, from, to);
  await tester.pump(AppMotion.move - _halfMove);
  _expectAt(tester, to);
}

void main() {
  testWidgets('AC-12: Off to On cuts to On in one frame', (tester) async {
    await _pumpLoaded(tester, stored: false);

    await _startMoveTo(tester, onOption);

    _expectAt(tester, onOption);
  });

  testWidgets('AC-13: On to Off slides over the move duration', (tester) async {
    await _pumpLoaded(tester, stored: true);

    await _startMoveTo(tester, offOption);

    await _expectSlide(tester, onOption, offOption);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-14: with $name on, Auto to On cuts', (tester) async {
      useReduceMotionSetting(tester, setting);
      await _pumpLoaded(tester);

      await _startMoveTo(tester, onOption);

      _expectAt(tester, onOption);
    });
  }

  // Only iOS, because this file runs on the normal test binding, which cuts
  // every animation while Android removes them. animation_limit_choice_test
  // covers Android on the app's own animation limit.
  testWidgets('AC-14: with Reduce Motion (iOS) on, Auto to Off slides', (
    tester,
  ) async {
    useReduceMotionSetting(
      tester,
      const FakeAccessibilityFeatures(reduceMotion: true),
    );
    await _pumpLoaded(tester);

    await _startMoveTo(tester, offOption);

    await _expectSlide(tester, autoOption, offOption);
  });

  testWidgets('AC-14: with the phone off, Auto to Off slides', (tester) async {
    await _pumpLoaded(tester);

    await _startMoveTo(tester, offOption);

    await _expectSlide(tester, autoOption, offOption);
  });

  testWidgets('AC-14: with the phone off, Auto to On cuts', (tester) async {
    await _pumpLoaded(tester);

    await _startMoveTo(tester, onOption);

    _expectAt(tester, onOption);
  });

  testWidgets('AC-15: tapping On during a slide cuts straight to On, and '
      'tapping Off next slides', (tester) async {
    await _pumpLoaded(tester);
    await _startMoveTo(tester, offOption);
    await tester.pump(_halfMove);
    _expectSliding(tester, autoOption, offOption);

    await _startMoveTo(tester, onOption);
    expect(preferenceOf(tester).choice, isTrue);
    _expectAt(tester, onOption);

    await _startMoveTo(tester, offOption);
    await _expectSlide(tester, onOption, offOption);
  });
}
