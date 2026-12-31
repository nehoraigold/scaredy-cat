import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';

import '../../fakes/platform_call_recorder.dart';
import '../../fakes/scare_at.dart';
import '../material_app_harness.dart';

void main() {
  // No app theme here, so the tile must turn feedback off itself.
  testWidgets('AC-4: a scare tile turns feedback off and taps silently', (
    tester,
  ) async {
    final calls = PlatformCallRecorder.start(tester);
    await pumpInMaterialApp(
      tester,
      JumpScareTile(scareAt(seconds(65)), showsTime: true),
    );

    await tester.tap(find.byType(JumpScareTile));
    await tester.pumpAndSettle();

    expect(
      tester.widget<InkWell>(find.byType(InkWell)).enableFeedback,
      isFalse,
    );
    expect(calls.sounds, 0);
    expect(calls.haptics, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
