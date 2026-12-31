import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/settings/display_motion_area.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../screens/settings_screen_harness.dart';
import 'display_motion_harness.dart';

final _header = find.byType(ScreenHeader);
final _phoneOn = reduceMotionSettings.values.first;

void main() {
  testWidgets('AC-2: with nothing saved, Auto is selected', (tester) async {
    await pumpDisplayMotion(tester);

    expect(selectedOption(tester), autoOption);
    expect(isReducedAt(tester, _header), isFalse);
  });

  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    testWidgets('AC-3: Auto follows $name live, and the menu summary '
        'with it', (tester) async {
      final app = await pumpDisplayMotion(tester);

      useReduceMotionSetting(tester, setting);
      await tester.pumpAndSettle();
      expect(isReducedAt(tester, _header), isTrue);
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.pumpAndSettle();
      expect(isReducedAt(tester, _header), isFalse);
      useReduceMotionSetting(tester, setting);
      await tester.pumpAndSettle();
      await app.systemBack(tester);

      expect(displayMotionSummary(tester), DisplayMotionArea.reducedSummary);
      await openArea(tester, DisplayMotionArea.title);
      expect(selectedOption(tester), autoOption);
    });

    testWidgets('AC-4: with $name on, On reduces motion', (tester) async {
      useReduceMotionSetting(tester, setting);
      await pumpDisplayMotion(tester);

      await chooseReduceMotion(tester, onOption);

      expect(selectedOption(tester), onOption);
      expect(isReducedAt(tester, _header), isTrue);
    });

    testWidgets('AC-5: with $name on, Off stops reduced motion, even when '
        'the flag changes after', (tester) async {
      useReduceMotionSetting(tester, setting);
      await pumpDisplayMotion(tester);

      await chooseReduceMotion(tester, offOption);
      expect(isReducedAt(tester, _header), isFalse);
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.pumpAndSettle();
      useReduceMotionSetting(tester, setting);
      await tester.pumpAndSettle();

      expect(selectedOption(tester), offOption);
      expect(isReducedAt(tester, _header), isFalse);
    });
  }

  testWidgets('AC-4: with the phone off, On reduces motion and the summary '
      'reads Reduce motion on', (tester) async {
    final app = await pumpDisplayMotion(tester);

    await chooseReduceMotion(tester, onOption);
    expect(isReducedAt(tester, _header), isTrue);
    await app.systemBack(tester);

    expect(displayMotionSummary(tester), DisplayMotionArea.reducedSummary);
  });

  for (final (from, phoneOn) in [(onOption, false), (offOption, true)]) {
    testWidgets('AC-6: Auto after $from follows the phone at once and live '
        'afterwards', (tester) async {
      if (phoneOn) useReduceMotionSetting(tester, _phoneOn);
      await pumpDisplayMotion(tester);
      await chooseReduceMotion(tester, from);

      await chooseReduceMotion(tester, autoOption);
      expect(isReducedAt(tester, _header), phoneOn);
      if (phoneOn) {
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      } else {
        useReduceMotionSetting(tester, _phoneOn);
      }
      await tester.pumpAndSettle();

      expect(isReducedAt(tester, _header), !phoneOn);
      expect(selectedOption(tester), autoOption);
    });
  }

  for (final (stored, expected) in [
    (true, onOption),
    (false, offOption),
    (null, autoOption),
  ]) {
    testWidgets('AC-8: a stored $stored under reduce_motion shows $expected '
        'and is not rewritten', (tester) async {
      final app = await pumpDisplayMotion(tester, stored: stored);

      expect(selectedOption(tester), expected);
      expect(await app.preferenceStore.readBool('reduce_motion'), stored);
      expect(app.preferenceStore.containsKey('reduce_motion'), stored != null);
    });
  }
}
