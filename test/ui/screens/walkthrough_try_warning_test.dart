import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/settings/scare_filter_preference.dart';
import 'package:scaredy_cat/application/settings/warning_lead_time_preference.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/domain/warnings/warning_lead_time.dart';
import 'package:scaredy_cat/ui/components/warnings/haptic_status_message.dart';

import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/platform_call_recorder.dart';
import '../app_harness.dart';
import 'walkthrough_harness.dart';

final _untried = find.text("Try it now, so you'll know it in the dark.");
final _tried = find.text(
  "Feel nothing? Check vibration in your phone's settings.",
);

/// Warns about major scares only, as early as it can.
InMemoryPreferenceStore _strictestWarnings() => InMemoryPreferenceStore({
  ScareFilterPreference.key: true,
  WarningLeadTimePreference.key: WarningLeadTime.values.last.duration.inSeconds,
});

void main() {
  testWidgets('#547 AC-14: each tap on Try vibrates once, and the first '
      'changes the card\'s words for good', (tester) async {
    final app = await pumpWalkthrough(tester);
    expect(_untried, findsOneWidget);

    await tapAndSettle(tester, tryButton);
    expect(app.hapticDevice.vibrations, 1);
    expect(_untried, findsNothing);
    expect(_tried, findsOneWidget);

    await tapAndSettle(tester, tryButton);
    await tapAndSettle(tester, tryButton);
    expect(app.hapticDevice.vibrations, 3);
    expect(_tried, findsOneWidget);
    expect(tryButton.hitTestable(), findsOneWidget);
  });

  testWidgets(
    '#547 AC-15: whatever the warning settings, Try is one vibration at once '
    'and nothing else',
    (tester) async {
      final calls = PlatformCallRecorder.start(tester);
      final app = await pumpWalkthrough(
        tester,
        app: AppHarness(const [], preferenceStore: _strictestWarnings()),
      );

      await tester.tap(tryButton);
      expect(app.hapticDevice.vibrations, 1);
      await tester.pumpAndSettle();

      expect(app.hapticDevice.vibrations, 1);
      expect(calls.sounds, 0);
      expect(calls.haptics, isEmpty);
      expect(app.tapFeedback.tapCount, 0);
      expect(app.alert.warned, isEmpty);
      expect(app.backgroundWarningScheduler.scheduled, isEmpty);
      expect(app.warningTestSender.calls, isEmpty);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('#547 AC-16: the card stays tried after Next and Back, which '
      'give no vibration or tap feedback', (tester) async {
    final app = await pumpWalkthrough(tester);
    await tapAndSettle(tester, tryButton);

    await tapAndSettle(tester, nextButton);
    await tapAndSettle(tester, headerBack);

    expect(_tried, findsOneWidget);
    expect(_untried, findsNothing);
    expect(app.hapticDevice.vibrations, 1);
    expect(app.tapFeedback.tapCount, 0);
  });

  testWidgets('#547 AC-17: a phone that can\'t vibrate says so, with no Try '
      'button, and Next and Skip still work', (tester) async {
    final app = await pumpWalkthrough(
      tester,
      app: AppHarness(const [])..hapticDevice.isUnavailable = true,
    );

    expect(find.text(HapticStatusMessage.unavailable.text), findsOneWidget);
    expect(_untried, findsNothing);
    expect(tryButton, findsNothing);

    await tapAndSettle(tester, nextButton);
    expectStep(WalkthroughStep.sync);
    await tapAndSettle(tester, nextButton);
    expectStep(WalkthroughStep.spoilerFree);
    await goBackToStart(tester, from: WalkthroughStep.spoilerFree);
    await tapAndSettle(tester, skipButton);

    expectBackOnSettings();
    expect(app.hapticDevice.vibrations, 0);
  });
}
