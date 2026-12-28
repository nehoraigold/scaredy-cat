import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/screen_header.dart';

import '../../fakes/reduce_motion_settings.dart';
import 'display_motion_harness.dart';

final _header = find.byType(ScreenHeader);

void main() {
  testWidgets('AC-1: untouched, with the phone off, the switch is off', (
    tester,
  ) async {
    await pumpDisplayMotion(tester);

    expect(switchValue(tester), isFalse);
    expect(isReducedAt(tester, _header), isFalse);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-2: untouched, with $name on, the switch is on', (
      tester,
    ) async {
      useReduceMotionSetting(tester, setting);
      await pumpDisplayMotion(tester);

      expect(switchValue(tester), isTrue);
      expect(isReducedAt(tester, _header), isTrue);
    });

    testWidgets('AC-6: a stored off wins over $name at start', (tester) async {
      useReduceMotionSetting(tester, setting);
      await pumpDisplayMotion(tester, stored: false);

      expect(switchValue(tester), isFalse);
      expect(isReducedAt(tester, _header), isFalse);
    });
  }

  testWidgets('AC-6: a stored on wins over the phone being off at start', (
    tester,
  ) async {
    await pumpDisplayMotion(tester, stored: true);

    expect(switchValue(tester), isTrue);
    expect(isReducedAt(tester, _header), isTrue);
  });

  testWidgets('AC-3: untouched, the switch follows a phone change while the '
      'screen is open; after a choice it does not', (tester) async {
    await pumpDisplayMotion(tester);

    useReduceMotionSetting(tester, reduceMotionSettings.values.first);
    await tester.pumpAndSettle();
    expect(switchValue(tester), isTrue);

    await tapReduceMotion(tester);
    expect(switchValue(tester), isFalse);
    useReduceMotionSetting(tester, reduceMotionSettings.values.last);
    await tester.pumpAndSettle();

    expect(switchValue(tester), isFalse);
    expect(isReducedAt(tester, _header), isFalse);
  });
}
