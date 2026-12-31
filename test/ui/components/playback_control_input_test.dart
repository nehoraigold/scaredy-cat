import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';

import 'component_harness.dart';

final _control = find.byType(PlaybackControl);
final _button = find.byType(IconButton);

void main() {
  testWidgets('AC-13: a tap runs the callback exactly once', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      PlaybackControl(isPlaying: false, onPressed: () => taps++),
    );

    await tester.tap(_control);

    expect(taps, 1);
  });

  testWidgets('AC-13: a null callback disables it but keeps its name', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      const PlaybackControl(isPlaying: false, onPressed: null),
    );

    await tester.tap(_control, warnIfMissed: false);

    expect(tester.takeException(), isNull);
    expect(
      tester.getSemantics(_button),
      isSemantics(
        tooltip: PlaybackControl.playLabel,
        isButton: true,
        isEnabled: false,
      ),
    );
    semantics.dispose();
  });

  testWidgets('AC-14: meets the tap target and labeled target guidelines', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      PlaybackControl(isPlaying: true, onPressed: () {}),
    );

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(
      tester.getSemantics(_button),
      isSemantics(tooltip: PlaybackControl.pauseLabel, isButton: true),
    );
    semantics.dispose();
  });

  testWidgets('AC-23: five quick taps run the callback five times', (
    tester,
  ) async {
    var taps = 0;
    await pumpComponent(
      tester,
      PlaybackControl(isPlaying: false, onPressed: () => taps++),
    );

    for (var i = 0; i < 5; i++) {
      await tester.tap(_control);
    }

    expect(tester.takeException(), isNull);
    expect(taps, 5);
  });
}
