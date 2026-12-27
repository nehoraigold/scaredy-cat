import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/jump_scare_tile.dart';

import '../../fakes/platform_call_recorder.dart';
import '../../fakes/scare_at.dart';
import '../../fakes/scare_visibilities.dart';
import '../material_app_harness.dart';

void main() {
  // No app theme here: ExpansionTile's own default would beat it anyway, so
  // the tile must turn feedback off itself.
  testWidgets('AC-4: a scare tile turns feedback off and taps silently', (
    tester,
  ) async {
    final calls = PlatformCallRecorder.start(tester);
    await pumpInMaterialApp(
      tester,
      JumpScareTile(scareAt(seconds(65)), visibility: revealEverything),
    );

    await tester.tap(find.byType(JumpScareTile));
    await tester.pumpAndSettle();

    expect(
      tester.widget<ExpansionTile>(find.byType(ExpansionTile)).enableFeedback,
      isFalse,
    );
    expect(calls.sounds, 0);
    expect(calls.haptics, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
