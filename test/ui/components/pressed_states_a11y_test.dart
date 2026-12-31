import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/ui/components/jump_scares/jump_scare_tile.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

import '../material_app_harness.dart';
import 'now_playing_bar_harness.dart';

void main() {
  testWidgets('AC-6c: the toggle is still one labeled button with no '
      'children, read once', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(125));

    final label = find.bySemanticsLabel(PlaybackControl.pauseLabel);
    expect(label, findsOneWidget);
    final toggle = tester.getSemantics(label);
    expect(toggle, isSemantics(isButton: true, hasTapAction: true));
    expect(toggle.childrenCount, 0);
    semantics.dispose();
  });

  testWidgets('AC-6d: the now-playing bar keeps 48 dp tap targets', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(125));

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('AC-6d: the Movie screen with a scare expanding meets the tap '
      'target guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpInMaterialApp(tester, MovieScreen(testMovie));
    await tester.tap(find.byType(JumpScareTile).first);
    await tester.pump(const Duration(milliseconds: 125));

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
