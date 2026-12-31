import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/platform_call_recorder.dart';
import '../../fakes/scare_at.dart';
import '../components/skip_button_finders.dart';
import '../find_back_button.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';

void main() {
  testWidgets(
    '#403 AC-34: holding, picking and every way to close are silent, and the '
    'hold gives the only haptic',
    (tester) async {
      final app = await startSkippingAt(tester, seconds(90));
      final calls = PlatformCallRecorder.start(tester);

      for (final close in <Future<void> Function()>[
        () => tester.tap(stepOption(15)),
        () => tester.tap(stepOption(15)),
        () => tester.tap(skipForward, warnIfMissed: false),
        () => app.systemBack(tester),
        () => tester.tap(screenBackButton),
      ]) {
        app.tapFeedback.reset();
        await holdArrow(tester, skipBack);
        expect(stepPicker, findsOneWidget);
        await close();
        await tester.pumpAndSettle();
        expect(stepPicker, findsNothing);
        expect(app.tapFeedback.tapCount, 1);
      }

      expect(calls.sounds, 0);
      expect(calls.haptics, isEmpty);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}
